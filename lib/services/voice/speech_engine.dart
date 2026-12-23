import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../utils/app_logger.dart';
import '../../utils/tls_errors.dart';
import 'speech_download.dart';

/// The built-in speech engine could not be downloaded or started.
class SpeechEngineException implements Exception {
  final String message;
  const SpeechEngineException(this.message);

  @override
  String toString() => 'SpeechEngineException: $message';
}

enum SpeechEngineState { notInstalled, downloading, installed, starting, running, failed }

/// Why the engine failed, when Plezy can tell (theater PC, 2026-12-22: both
/// stopped voice search on a fresh Windows 10).
enum SpeechEngineProblem {
  /// The download's TLS check failed: Windows' root certificate list is out
  /// of date (see [isCertificateError]).
  certificates,

  /// whisper-server.exe couldn't load a DLL (exit 0xC0000135), normally the
  /// Microsoft Visual C++ runtime.
  vcRuntime,
}

@immutable
class SpeechEngineStatus {
  final SpeechEngineState state;

  /// 0..1 while downloading.
  final double progress;

  /// Set with [SpeechEngineState.failed] when the cause is known.
  final SpeechEngineProblem? problem;

  const SpeechEngineStatus(this.state, {this.progress = 0, this.problem});

  @override
  bool operator ==(Object other) =>
      other is SpeechEngineStatus && other.state == state && other.progress == progress && other.problem == problem;

  @override
  int get hashCode => Object.hash(state, progress, problem);
}

/// Windows' exit status for "a DLL the program needs was not found"
/// (STATUS_DLL_NOT_FOUND, 0xC0000135), as Dart reports it (signed or not).
bool isDllNotFoundExit(int code) => code == -1073741515 || code == 0xC0000135;

/// The Microsoft Visual C++ runtime DLLs whisper.cpp's Windows build imports
/// (dumpbin /dependents on release b5907: msvcp140, vcruntime140,
/// vcruntime140_1 and the OpenMP runtime vcomp140; the api-ms-win-crt-* ones
/// are part of Windows 10). Plezy ships all four next to plezy.exe
/// (windows/CMakeLists.txt, InstallRequiredSystemLibraries with OpenMP), and
/// a copy goes next to whisper-server.exe, so no machine-wide redistributable
/// is needed.
const speechEngineRuntimeDlls = ['msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll', 'vcomp140.dll'];

/// Starts a program; the real one is [Process.start], which on Windows starts a
/// console program without a window (CREATE_NO_WINDOW).
typedef SpeechProcessStarter =
    Future<Process> Function(String executable, List<String> arguments, {String? workingDirectory});

/// Plezy's own whisper.cpp server for Google TV remote voice search on Windows
/// (PLAN_SHA_94 option B, local/plans/remote-voice-windows.md). Adrian,
/// 2026-12-21: "B is great".
///
/// On first use it downloads whisper.cpp's Windows build and an English model
/// into Plezy's app data, checks both against pinned SHA-256 sums, then runs
/// `whisper-server --host 127.0.0.1 --port <free>` as a hidden child. The
/// runner ties the child to Plezy (a job object), so it ends when Plezy ends,
/// even after a crash. A server that dies is started again, a few times.
class ManagedSpeechEngine {
  ManagedSpeechEngine({
    required this.rootDirectory,
    http.Client Function()? clientFactory,
    SpeechProcessStarter? startProcess,
    Future<bool> Function(int pid)? adoptProcess,
    Future<int> Function()? freePort,
    Future<bool> Function(int port)? portAnswers,
    this.binary = speechEngineBinary,
    SpeechDownload Function(SpeechModel model)? modelDownload,
    this.readyTimeout = const Duration(seconds: 45),
    this.readyPoll = const Duration(milliseconds: 250),
    this.restartDelay = const Duration(seconds: 2),
    this.maxRestarts = 3,
    this.restartWindow = const Duration(minutes: 10),
    Future<Directory?> Function()? runtimeSource,
  }) : _runtimeSource = runtimeSource ?? _plezyFolder,
       _clientFactory = clientFactory ?? http.Client.new,
       _startProcess = startProcess ?? _defaultStart,
       _adoptProcess = adoptProcess ?? _adoptViaRunner,
       _freePort = freePort ?? _defaultFreePort,
       _portAnswers = portAnswers ?? ((port) => localPortAnswers(port)),
       _modelDownload = modelDownload ?? ((model) => model.download);

  static final ManagedSpeechEngine instance = ManagedSpeechEngine(rootDirectory: getApplicationSupportDirectory);

  /// Where `speech/` goes: Plezy's app data.
  final Future<Directory> Function() rootDirectory;
  final http.Client Function() _clientFactory;
  final SpeechProcessStarter _startProcess;
  final Future<bool> Function(int pid) _adoptProcess;
  final Future<int> Function() _freePort;
  final Future<bool> Function(int port) _portAnswers;

  /// Where the Visual C++ runtime DLLs are copied from: Plezy's own folder.
  final Future<Directory?> Function() _runtimeSource;

  /// whisper.cpp's Windows build.
  final SpeechDownload binary;
  final SpeechDownload Function(SpeechModel model) _modelDownload;
  final Duration readyTimeout;
  final Duration readyPoll;
  final Duration restartDelay;
  final int maxRestarts;
  final Duration restartWindow;

  /// What the settings page shows.
  final ValueNotifier<SpeechEngineStatus> status = ValueNotifier(
    const SpeechEngineStatus(SpeechEngineState.notInstalled),
  );

  /// Files the server needs from the release zip; the rest (test programs,
  /// other tools) stays out.
  static bool _keepFromZip(String name) =>
      name == 'whisper-server.exe' || name == 'whisper.dll' || (name.startsWith('ggml') && name.endsWith('.dll'));

  static const serverExe = 'whisper-server.exe';

  Future<void>? _installing;
  Future<Uri>? _starting;
  Process? _process;
  SpeechModel? _runningModel;
  int? _port;
  final _restarts = <DateTime>[];
  final _lastLines = ListQueue<String>();
  bool _runtimeCopyLogged = false;
  bool _dllMissingLogged = false;

  /// The address clips go to, while the server runs [model] (any model when
  /// null).
  Uri? endpointFor([SpeechModel? model]) {
    final port = _port;
    if (_process == null || port == null) return null;
    if (model != null && model != _runningModel) return null;
    return Uri.parse('http://127.0.0.1:$port/inference');
  }

  Future<Directory> _speechDir() async => Directory(p.join((await rootDirectory()).path, 'speech'));

  Future<Directory> _engineDir() async => Directory(p.join((await _speechDir()).path, speechEngineRelease));

  Future<File> _modelFile(SpeechModel model) async =>
      File(p.join((await _speechDir()).path, 'models', _modelDownload(model).name));

  Future<bool> _binaryInstalled() async => File(p.join((await _engineDir()).path, serverExe)).exists();

  Future<bool> _modelInstalled(SpeechModel model) async {
    final file = await _modelFile(model);
    return await file.exists() && await file.length() == _modelDownload(model).size;
  }

  /// Whether the engine and [model] are on disk.
  Future<bool> isInstalled(SpeechModel model) async => await _binaryInstalled() && await _modelInstalled(model);

  /// Bytes still to download for [model]: 0 when installed.
  Future<int> bytesToDownload(SpeechModel model) async =>
      (await _binaryInstalled() ? 0 : binary.size) + (await _modelInstalled(model) ? 0 : _modelDownload(model).size);

  /// Brings [status] in line with the disk, unless something is in progress.
  Future<void> refresh(SpeechModel model) async {
    final busy = {SpeechEngineState.downloading, SpeechEngineState.starting, SpeechEngineState.running};
    if (busy.contains(status.value.state)) return;
    status.value = SpeechEngineStatus(
      await isInstalled(model) ? SpeechEngineState.installed : SpeechEngineState.notInstalled,
    );
  }

  /// Downloads whatever [model] still needs. Safe to call while a download is
  /// running: the caller waits for that one.
  Future<void> install(SpeechModel model) => _installing ??= _install(model).whenComplete(() => _installing = null);

  Future<void> _install(SpeechModel model) async {
    final needBinary = !await _binaryInstalled();
    final needModel = !await _modelInstalled(model);
    if (!needBinary && !needModel) {
      if (_process == null) status.value = const SpeechEngineStatus(SpeechEngineState.installed);
      return;
    }
    final modelDownload = _modelDownload(model);
    final total = (needBinary ? binary.size : 0) + (needModel ? modelDownload.size : 0);
    var done = 0;
    void report(int bytes) {
      done += bytes;
      final progress = total == 0 ? 0.0 : min(done / total, 1.0);
      // Whole percents only, so the page isn't rebuilt for every chunk.
      if ((progress * 100).floor() != (status.value.progress * 100).floor() ||
          status.value.state != SpeechEngineState.downloading) {
        status.value = SpeechEngineStatus(SpeechEngineState.downloading, progress: progress);
      }
    }

    status.value = const SpeechEngineStatus(SpeechEngineState.downloading);
    appLogger.i('Speech engine: downloading ${total ~/ 1000000} MB (${model.name})');
    final speechDir = await _speechDir();
    try {
      if (needBinary) {
        final zip = File(p.join(speechDir.path, binary.name));
        await _download(binary, zip, report);
        await _unpack(zip, await _engineDir());
        await zip.delete();
        await _copyRuntime(await _engineDir());
      }
      if (needModel) {
        await _download(modelDownload, await _modelFile(model), report);
      }
      appLogger.i('Speech engine: downloaded and checked');
      status.value = SpeechEngineStatus(_process == null ? SpeechEngineState.installed : SpeechEngineState.running);
    } on Object catch (e) {
      final certificates = isCertificateError(e);
      appLogger.w(
        certificates
            ? "Speech engine: download failed: Windows' root certificate list is out of date (run Windows Update)"
            : 'Speech engine: download failed',
        error: e,
      );
      status.value = SpeechEngineStatus(
        SpeechEngineState.failed,
        problem: certificates ? SpeechEngineProblem.certificates : null,
      );
      if (e is SpeechEngineException) rethrow;
      throw SpeechEngineException('download failed: $e');
    }
  }

  /// Streams [download] to [target] through a `.part` file, checking size and
  /// SHA-256 before the file takes its real name.
  Future<void> _download(SpeechDownload download, File target, void Function(int bytes) report) async {
    await target.parent.create(recursive: true);
    final part = File('${target.path}.part');
    final client = _clientFactory();
    try {
      final response = await client.send(http.Request('GET', download.url));
      if (response.statusCode != 200) {
        throw SpeechEngineException('${download.name}: the server answered ${response.statusCode}');
      }
      final digestSink = _DigestSink();
      final hasher = sha256.startChunkedConversion(digestSink);
      final out = part.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.stream) {
          received += chunk.length;
          if (received > download.size) {
            throw SpeechEngineException('${download.name}: larger than expected');
          }
          hasher.add(chunk);
          out.add(chunk);
          report(chunk.length);
        }
      } finally {
        await out.close();
      }
      hasher.close();
      if (received != download.size) {
        throw SpeechEngineException('${download.name}: got $received bytes, expected ${download.size}');
      }
      final digest = digestSink.value.toString();
      if (digest != download.sha256) {
        throw SpeechEngineException('${download.name}: checksum does not match');
      }
      if (await target.exists()) await target.delete();
      await part.rename(target.path);
    } finally {
      client.close();
      if (await part.exists()) await part.delete();
    }
  }

  /// Unpacks the server and its libraries into [dir], through a temporary
  /// folder so a half-written engine is never mistaken for a whole one.
  Future<void> _unpack(File zip, Directory dir) async {
    final archive = ZipDecoder().decodeBytes(await zip.readAsBytes());
    final temp = Directory('${dir.path}.part');
    if (await temp.exists()) await temp.delete(recursive: true);
    await temp.create(recursive: true);
    var found = false;
    for (final entry in archive) {
      if (!entry.isFile) continue;
      final name = p.posix.basename(entry.name.replaceAll(r'\', '/'));
      if (!_keepFromZip(name)) continue;
      found = found || name == serverExe;
      await File(p.join(temp.path, name)).writeAsBytes(entry.content);
    }
    if (!found) {
      await temp.delete(recursive: true);
      throw const SpeechEngineException('the download has no whisper-server.exe');
    }
    if (await dir.exists()) await dir.delete(recursive: true);
    await temp.rename(dir.path);
  }

  /// Copies the Visual C++ runtime DLLs Plezy ships next to the server, when
  /// one is missing or differs (a Plezy update can bring newer ones). Never
  /// fatal: a machine with the redistributable installed needs none of them.
  Future<void> _copyRuntime(Directory engineDir) async {
    try {
      final source = await _runtimeSource();
      if (source == null || !await engineDir.exists()) return;
      for (final name in speechEngineRuntimeDlls) {
        final from = File(p.join(source.path, name));
        if (!await from.exists()) continue;
        final to = File(p.join(engineDir.path, name));
        if (await to.exists() && await to.length() == await from.length()) continue;
        await from.copy(to.path);
      }
    } on Object catch (e) {
      if (!_runtimeCopyLogged) {
        _runtimeCopyLogged = true;
        appLogger.w('Speech engine: could not copy the Visual C++ runtime next to the server', error: e);
      }
    }
  }

  void _logDllMissing() {
    if (_dllMissingLogged) return;
    _dllMissingLogged = true;
    appLogger.w(
      'Speech engine: whisper-server could not load a DLL (0xC0000135) - '
      'the Microsoft Visual C++ runtime is missing',
    );
  }

  /// Starts the server with [model] (stopping one that runs another model) and
  /// waits until it answers. Throws [SpeechEngineException] when the engine
  /// isn't installed or the server won't come up.
  Future<Uri> start(SpeechModel model) {
    final running = endpointFor(model);
    if (running != null) return Future.value(running);
    return _starting ??= _start(model).whenComplete(() => _starting = null);
  }

  Future<Uri> _start(SpeechModel model) async {
    if (!await isInstalled(model)) throw const SpeechEngineException('not downloaded');
    await stop();
    status.value = const SpeechEngineStatus(SpeechEngineState.starting);
    final engineDir = await _engineDir();
    await _copyRuntime(engineDir);
    final port = await _freePort();
    final threads = min(max(Platform.numberOfProcessors ~/ 2, 2), 8);
    final arguments = [
      '--model',
      (await _modelFile(model)).path,
      '--host',
      '127.0.0.1',
      '--port',
      '$port',
      '--language',
      'en',
      '--threads',
      '$threads',
    ];
    final Process process;
    try {
      process = await _startProcess(p.join(engineDir.path, serverExe), arguments, workingDirectory: engineDir.path);
    } on Object catch (e) {
      status.value = const SpeechEngineStatus(SpeechEngineState.failed);
      throw SpeechEngineException('could not start the server: $e');
    }
    _process = process;
    _runningModel = model;
    _port = port;
    _lastLines.clear();
    _drain(process.stdout);
    _drain(process.stderr);
    var exited = false;
    int? serverExit;
    unawaited(
      process.exitCode.then((code) {
        exited = true;
        serverExit = code;
        _onExit(process, code);
      }),
    );
    try {
      if (!await _adoptProcess(process.pid)) {
        appLogger.w('Speech engine: could not tie the server to Plezy; it may outlive Plezy');
      }
    } on Object catch (e) {
      appLogger.w('Speech engine: could not tie the server to Plezy', error: e);
    }

    final deadline = DateTime.now().add(readyTimeout);
    while (!exited && DateTime.now().isBefore(deadline)) {
      if (await _portAnswers(port)) {
        if (!identical(_process, process)) break;
        appLogger.i('Speech engine: ready on port $port (${model.name}, $threads threads)');
        status.value = const SpeechEngineStatus(SpeechEngineState.running);
        return Uri.parse('http://127.0.0.1:$port/inference');
      }
      await Future<void>.delayed(readyPoll);
    }
    final dllMissing = serverExit != null && isDllNotFoundExit(serverExit!);
    final reason = dllMissing
        ? 'the server could not load the Microsoft Visual C++ runtime'
        : exited
        ? 'the server stopped while starting'
        : 'the server did not answer in time';
    if (identical(_process, process)) {
      _process = null;
      _runningModel = null;
      _port = null;
      process.kill();
    }
    _logLastLines();
    if (dllMissing) _logDllMissing();
    status.value = SpeechEngineStatus(
      SpeechEngineState.failed,
      problem: dllMissing ? SpeechEngineProblem.vcRuntime : null,
    );
    throw SpeechEngineException(reason);
  }

  void _drain(Stream<List<int>> stream) {
    stream
        .transform(const Utf8Decoder(allowMalformed: true))
        .transform(const LineSplitter())
        .listen(
          (line) {
            _lastLines.add(line);
            while (_lastLines.length > 20) {
              _lastLines.removeFirst();
            }
          },
          onError: (_) {},
          cancelOnError: false,
        );
  }

  void _logLastLines() {
    if (_lastLines.isEmpty) return;
    appLogger.w('Speech engine: last server output:\n${_lastLines.join('\n')}');
  }

  void _onExit(Process process, int code) {
    // A stop() or a newer start already moved on from this process.
    if (!identical(_process, process)) return;
    final model = _runningModel;
    _process = null;
    _runningModel = null;
    _port = null;
    appLogger.w('Speech engine: server exited with code $code');
    _logLastLines();
    if (isDllNotFoundExit(code)) {
      // Starting it again can't help: the DLL is still missing.
      _logDllMissing();
      status.value = const SpeechEngineStatus(SpeechEngineState.failed, problem: SpeechEngineProblem.vcRuntime);
      return;
    }
    final now = DateTime.now();
    _restarts.removeWhere((at) => now.difference(at) > restartWindow);
    if (model == null || _restarts.length >= maxRestarts) {
      status.value = const SpeechEngineStatus(SpeechEngineState.failed);
      return;
    }
    _restarts.add(now);
    status.value = const SpeechEngineStatus(SpeechEngineState.starting);
    unawaited(
      Future<void>.delayed(restartDelay).then((_) async {
        if (_process != null || _starting != null) return;
        try {
          await start(model);
        } on SpeechEngineException catch (e) {
          appLogger.w('Speech engine: restart failed: ${e.message}');
        }
      }),
    );
  }

  /// Stops the server, if it runs.
  Future<void> stop() async {
    final process = _process;
    _process = null;
    _runningModel = null;
    _port = null;
    if (process == null) return;
    process.kill();
    appLogger.i('Speech engine: stopped');
    if (status.value.state == SpeechEngineState.running || status.value.state == SpeechEngineState.starting) {
      status.value = const SpeechEngineStatus(SpeechEngineState.installed);
    }
  }

  /// Stops the server and deletes the engine and every model.
  Future<void> remove() async {
    await _installing?.catchError((Object _) {});
    await stop();
    final dir = await _speechDir();
    if (await dir.exists()) await dir.delete(recursive: true);
    appLogger.i('Speech engine: removed');
    status.value = const SpeechEngineStatus(SpeechEngineState.notInstalled);
  }

  @visibleForTesting
  int? get runningPid => _process?.pid;

  /// Plezy's own install folder (where plezy.exe and its runtime DLLs are),
  /// on Windows only.
  static Future<Directory?> _plezyFolder() async =>
      Platform.isWindows ? File(Platform.resolvedExecutable).parent : null;

  static Future<Process> _defaultStart(String executable, List<String> arguments, {String? workingDirectory}) =>
      Process.start(executable, arguments, workingDirectory: workingDirectory);

  /// The runner puts the server in a job object that closes with Plezy
  /// (windows/runner/flutter_window.cpp, "adoptChild").
  static Future<bool> _adoptViaRunner(int pid) async {
    try {
      return await const MethodChannel('com.plezy/atvv_remote').invokeMethod<bool>('adoptChild', pid) ?? false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<int> _defaultFreePort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }
}

/// Whether something accepts connections on 127.0.0.1:[port].
Future<bool> localPortAnswers(int port, {Duration timeout = const Duration(milliseconds: 300)}) async {
  try {
    final socket = await Socket.connect(InternetAddress.loopbackIPv4, port, timeout: timeout);
    socket.destroy();
    return true;
  } on Object {
    return false;
  }
}

class _DigestSink implements Sink<Digest> {
  late Digest value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
