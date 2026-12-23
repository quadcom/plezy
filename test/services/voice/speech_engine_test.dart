import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:plezy/services/voice/speech_download.dart';
import 'package:plezy/services/voice/speech_engine.dart';
import 'package:plezy/utils/tls_errors.dart';

/// A whisper-server stand-in: [kill] or [exit] ends it.
class FakeProcess implements Process {
  FakeProcess(this.pid);

  @override
  final int pid;
  final _exit = Completer<int>();
  final _stdout = StreamController<List<int>>();
  final _stderr = StreamController<List<int>>();
  bool killed = false;

  void exit(int code) {
    if (_exit.isCompleted) return;
    _exit.complete(code);
    unawaited(_stdout.close());
    unawaited(_stderr.close());
  }

  void say(String line) => _stderr.add(utf8.encode('$line\n'));

  @override
  Future<int> get exitCode => _exit.future;

  @override
  bool kill([ProcessSignal signal = ProcessSignal.sigterm]) {
    killed = true;
    exit(-1);
    return true;
  }

  @override
  Stream<List<int>> get stdout => _stdout.stream;

  @override
  Stream<List<int>> get stderr => _stderr.stream;

  @override
  IOSink get stdin => throw UnimplementedError('the server takes no input');
}

Uint8List _zip(Map<String, List<int>> files) {
  final archive = Archive();
  for (final entry in files.entries) {
    archive.add(ArchiveFile.bytes(entry.key, Uint8List.fromList(entry.value)));
  }
  return Uint8List.fromList(ZipEncoder().encodeBytes(archive));
}

SpeechDownload _pin(String name, List<int> bytes) => SpeechDownload(
  name: name,
  address: 'https://example.test/$name',
  size: bytes.length,
  sha256: sha256.convert(bytes).toString(),
);

void main() {
  late Directory root;
  late Uint8List zipBytes;
  late List<int> modelBytes;
  late Map<String, List<int>> served;
  late List<String> requested;
  late List<FakeProcess> started;
  late List<List<String>> startArgs;
  late List<int> adopted;
  late Set<int> answering;
  late int nextPort;

  ManagedSpeechEngine engine({
    SpeechDownload? binary,
    SpeechDownload? model,
    int maxRestarts = 2,
    Directory? runtime,
    http.Client Function()? client,
  }) {
    return ManagedSpeechEngine(
      rootDirectory: () async => root,
      runtimeSource: () async => runtime,
      clientFactory:
          client ??
          () => MockClient.streaming((request, _) async {
            final name = request.url.pathSegments.last;
            requested.add(name);
            final bytes = served[name];
            if (bytes == null) return http.StreamedResponse(const Stream.empty(), 404);
            // Two chunks, so progress moves.
            final half = bytes.length ~/ 2;
            return http.StreamedResponse(Stream.fromIterable([bytes.sublist(0, half), bytes.sublist(half)]), 200);
          }),
      startProcess: (exe, args, {workingDirectory}) async {
        final process = FakeProcess(1000 + started.length);
        started.add(process);
        startArgs.add([exe, ...args]);
        return process;
      },
      adoptProcess: (pid) async {
        adopted.add(pid);
        return true;
      },
      freePort: () async => nextPort++,
      portAnswers: (port) async => answering.contains(port),
      binary: binary ?? _pin('whisper-bin-x64.zip', zipBytes),
      modelDownload: (_) => model ?? _pin('ggml-base.en.bin', modelBytes),
      readyTimeout: const Duration(milliseconds: 300),
      readyPoll: const Duration(milliseconds: 10),
      restartDelay: const Duration(milliseconds: 10),
      maxRestarts: maxRestarts,
    );
  }

  setUp(() async {
    root = await Directory.systemTemp.createTemp('speech_engine_test');
    zipBytes = _zip({
      'Release/whisper-server.exe': [1, 2, 3],
      'Release/whisper.dll': [4],
      'Release/ggml-base.dll': [5],
      'Release/ggml-cpu-haswell.dll': [6],
      'Release/main.exe': [7],
      'Release/SDL2.dll': [8],
    });
    modelBytes = List.generate(5000, (i) => i % 251);
    served = {'whisper-bin-x64.zip': zipBytes, 'ggml-base.en.bin': modelBytes};
    requested = [];
    started = [];
    startArgs = [];
    adopted = [];
    answering = {};
    nextPort = 40100;
  });

  tearDown(() async {
    if (await root.exists()) await root.delete(recursive: true);
  });

  String speech(String rest) => '${root.path}${Platform.pathSeparator}speech${Platform.pathSeparator}$rest';

  test('downloads, checks and unpacks only the server and its libraries', () async {
    final e = engine();
    final progress = <double>[];
    e.status.addListener(() => progress.add(e.status.value.progress));
    expect(await e.isInstalled(SpeechModel.standard), isFalse);
    expect(await e.bytesToDownload(SpeechModel.standard), zipBytes.length + modelBytes.length);

    await e.install(SpeechModel.standard);

    expect(await e.isInstalled(SpeechModel.standard), isTrue);
    expect(e.status.value.state, SpeechEngineState.installed);
    final engineDir = Directory(speech(speechEngineRelease));
    final names = engineDir.listSync().map((f) => f.uri.pathSegments.last).toSet();
    expect(names, {'whisper-server.exe', 'whisper.dll', 'ggml-base.dll', 'ggml-cpu-haswell.dll'});
    expect(File(speech('whisper-bin-x64.zip')).existsSync(), isFalse);
    expect(progress.where((p) => p > 0 && p < 1), isNotEmpty);
    expect(await e.bytesToDownload(SpeechModel.standard), 0);

    // A second install downloads nothing.
    requested.clear();
    await e.install(SpeechModel.standard);
    expect(requested, isEmpty);
  });

  test('a file whose checksum does not match is refused and not kept', () async {
    final good = _pin('ggml-base.en.bin', modelBytes);
    final bad = SpeechDownload(name: good.name, address: good.address, size: good.size, sha256: '0' * 64);
    final e = engine(model: bad);
    await expectLater(e.install(SpeechModel.standard), throwsA(isA<SpeechEngineException>()));
    expect(e.status.value.state, SpeechEngineState.failed);
    expect(await e.isInstalled(SpeechModel.standard), isFalse);
    final models = Directory(speech('models'));
    expect(models.existsSync() ? models.listSync() : const [], isEmpty);
  });

  test('a server error fails the download', () async {
    served.remove('ggml-base.en.bin');
    final e = engine();
    await expectLater(e.install(SpeechModel.standard), throwsA(isA<SpeechEngineException>()));
    expect(await e.isInstalled(SpeechModel.standard), isFalse);
  });

  test('starts the server hidden on a free port, tied to Plezy, and waits for it', () async {
    final e = engine();
    await e.install(SpeechModel.standard);
    answering.add(40100);

    final endpoint = await e.start(SpeechModel.standard);

    expect(endpoint.toString(), 'http://127.0.0.1:40100/inference');
    expect(e.status.value.state, SpeechEngineState.running);
    expect(started, hasLength(1));
    expect(adopted, [started.single.pid]);
    final args = startArgs.single;
    expect(args.first, endsWith('whisper-server.exe'));
    expect(args, containsAllInOrder(['--host', '127.0.0.1', '--port', '40100', '--language', 'en']));
    expect(args[args.indexOf('--model') + 1], endsWith('ggml-base.en.bin'));
    expect(e.endpointFor(SpeechModel.standard), endpoint);
    expect(e.endpointFor(SpeechModel.accurate), isNull);

    // Asking again reuses the running server.
    expect(await e.start(SpeechModel.standard), endpoint);
    expect(started, hasLength(1));

    await e.stop();
    expect(started.single.killed, isTrue);
    expect(e.endpointFor(), isNull);
    expect(e.status.value.state, SpeechEngineState.installed);
  });

  test('refuses to start before the download', () async {
    final e = engine();
    await expectLater(e.start(SpeechModel.standard), throwsA(isA<SpeechEngineException>()));
    expect(started, isEmpty);
  });

  test('a server that never answers is stopped and reported', () async {
    final e = engine();
    await e.install(SpeechModel.standard);
    await expectLater(e.start(SpeechModel.standard), throwsA(isA<SpeechEngineException>()));
    expect(started.single.killed, isTrue);
    expect(e.status.value.state, SpeechEngineState.failed);
    expect(e.endpointFor(), isNull);
  });

  test('a server that dies is started again, a limited number of times', () async {
    final e = engine(maxRestarts: 2);
    await e.install(SpeechModel.standard);
    answering.addAll([40100, 40101, 40102, 40103]);
    await e.start(SpeechModel.standard);

    started.last.say('crash');
    started.last.exit(3);
    await waitForRunning(e, () => started.length == 2);
    expect(started, hasLength(2));
    expect(e.endpointFor().toString(), 'http://127.0.0.1:40101/inference');

    started.last.exit(3);
    await waitForRunning(e, () => started.length == 3);
    expect(started, hasLength(3));

    // The third death within the window is the end.
    started.last.exit(3);
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(started, hasLength(3));
    expect(e.status.value.state, SpeechEngineState.failed);
    expect(e.endpointFor(), isNull);
  });

  test('a stopped server is not restarted', () async {
    final e = engine();
    await e.install(SpeechModel.standard);
    answering.add(40100);
    await e.start(SpeechModel.standard);
    await e.stop();
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(started, hasLength(1));
  });

  test('switching model restarts the server with the new model', () async {
    final accurateBytes = List.generate(3000, (i) => (i * 7) % 256);
    served['ggml-small.en-q5_1.bin'] = accurateBytes;
    final e = ManagedSpeechEngine(
      rootDirectory: () async => root,
      clientFactory: () => MockClient.streaming((request, _) async {
        final bytes = served[request.url.pathSegments.last]!;
        return http.StreamedResponse(Stream.value(bytes), 200);
      }),
      startProcess: (exe, args, {workingDirectory}) async {
        final process = FakeProcess(2000 + started.length);
        started.add(process);
        startArgs.add([exe, ...args]);
        return process;
      },
      adoptProcess: (_) async => true,
      freePort: () async => nextPort++,
      portAnswers: (port) async => true,
      binary: _pin('whisper-bin-x64.zip', zipBytes),
      modelDownload: (model) => model == SpeechModel.standard
          ? _pin('ggml-base.en.bin', modelBytes)
          : _pin('ggml-small.en-q5_1.bin', accurateBytes),
      readyPoll: const Duration(milliseconds: 10),
    );
    await e.install(SpeechModel.standard);
    await e.start(SpeechModel.standard);
    await e.install(SpeechModel.accurate);
    await e.start(SpeechModel.accurate);
    expect(started, hasLength(2));
    expect(started.first.killed, isTrue);
    expect(startArgs.last[startArgs.last.indexOf('--model') + 1], endsWith('ggml-small.en-q5_1.bin'));
  });

  test('remove stops the server and deletes everything', () async {
    final e = engine();
    await e.install(SpeechModel.standard);
    answering.add(40100);
    await e.start(SpeechModel.standard);
    await e.remove();
    expect(started.single.killed, isTrue);
    expect(Directory(speech('')).existsSync(), isFalse);
    expect(e.status.value.state, SpeechEngineState.notInstalled);
  });

  group('fresh Windows (theater PC, 2026-12-22)', () {
    test('the Visual C++ runtime DLLs Plezy ships are copied next to the server', () async {
      final runtime = await Directory.systemTemp.createTemp('plezy_runtime');
      addTearDown(() => runtime.delete(recursive: true));
      // Plezy's folder has three of the four; the missing one is skipped.
      File('${runtime.path}/msvcp140.dll').writeAsBytesSync([1, 1]);
      File('${runtime.path}/vcruntime140.dll').writeAsBytesSync([2]);
      File('${runtime.path}/vcomp140.dll').writeAsBytesSync([3, 3, 3]);
      final e = engine(runtime: runtime);

      await e.install(SpeechModel.standard);

      String engineFile(String name) => speech('$speechEngineRelease${Platform.pathSeparator}$name');
      expect(File(engineFile('msvcp140.dll')).readAsBytesSync(), [1, 1]);
      expect(File(engineFile('vcruntime140.dll')).readAsBytesSync(), [2]);
      expect(File(engineFile('vcomp140.dll')).readAsBytesSync(), [3, 3, 3]);
      expect(File(engineFile('vcruntime140_1.dll')).existsSync(), isFalse);

      // A Plezy update brings a different copy: the next start replaces it;
      // one that was deleted comes back.
      File('${runtime.path}/msvcp140.dll').writeAsBytesSync([9, 9, 9, 9]);
      File(engineFile('vcomp140.dll')).deleteSync();
      answering.add(40100);
      await e.start(SpeechModel.standard);
      expect(File(engineFile('msvcp140.dll')).readAsBytesSync(), [9, 9, 9, 9]);
      expect(File(engineFile('vcomp140.dll')).readAsBytesSync(), [3, 3, 3]);
    });

    test('the copied set is the one whisper.cpp imports', () {
      expect(speechEngineRuntimeDlls, ['msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll', 'vcomp140.dll']);
    });

    test('a server that cannot load a DLL says the runtime is missing and is not restarted', () async {
      final e = engine(maxRestarts: 3);
      await e.install(SpeechModel.standard);
      final starting = e.start(SpeechModel.standard);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      started.single.exit(-1073741515);
      await expectLater(starting, throwsA(isA<SpeechEngineException>()));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(started, hasLength(1));
      expect(
        e.status.value,
        const SpeechEngineStatus(SpeechEngineState.failed, problem: SpeechEngineProblem.vcRuntime),
      );
    });

    test('a running server that dies for a missing DLL is not restarted either', () async {
      final e = engine(maxRestarts: 3);
      await e.install(SpeechModel.standard);
      answering.addAll([40100, 40101]);
      await e.start(SpeechModel.standard);
      started.single.exit(0xC0000135);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      expect(started, hasLength(1));
      expect(e.status.value.problem, SpeechEngineProblem.vcRuntime);
    });

    test('isDllNotFoundExit knows both forms of 0xC0000135 and nothing else', () {
      expect(isDllNotFoundExit(-1073741515), isTrue);
      expect(isDllNotFoundExit(3221225781), isTrue);
      expect(isDllNotFoundExit(1), isFalse);
      expect(isDllNotFoundExit(-1), isFalse);
    });

    test('a download refused by the certificate check says the certificate list is out of date', () async {
      final e = engine(
        client: () => MockClient((_) async => throw const HandshakeException('CERTIFICATE_VERIFY_FAILED')),
      );
      await expectLater(e.install(SpeechModel.standard), throwsA(isA<SpeechEngineException>()));
      expect(
        e.status.value,
        const SpeechEngineStatus(SpeechEngineState.failed, problem: SpeechEngineProblem.certificates),
      );
    });

    test('other download failures name no cause', () async {
      served.remove('ggml-base.en.bin');
      final e = engine();
      await expectLater(e.install(SpeechModel.standard), throwsA(isA<SpeechEngineException>()));
      expect(e.status.value.problem, isNull);
    });

    test('isCertificateError spots TLS certificate failures only', () {
      expect(isCertificateError(const HandshakeException('x')), isTrue);
      expect(isCertificateError(http.ClientException('CERTIFICATE_VERIFY_FAILED: unable to get local issuer')), isTrue);
      expect(isCertificateError(const SocketException('Connection refused')), isFalse);
      expect(isCertificateError(const SpeechEngineException('checksum does not match')), isFalse);
    });
  });

  test('the pinned downloads are whisper.cpp\'s own', () {
    expect(speechEngineBinary.url.host, 'github.com');
    expect(speechEngineBinary.url.path, startsWith('/ggml-org/whisper.cpp/releases/download/'));
    for (final model in SpeechModel.values) {
      expect(model.download.url.host, 'huggingface.co');
      expect(model.download.url.path, startsWith('/ggerganov/whisper.cpp/resolve/'));
      expect(model.download.sha256, hasLength(64));
    }
  });
}

/// Waits until [engine] has a running server again and [done] holds.
Future<void> waitForRunning(ManagedSpeechEngine engine, bool Function() done) async {
  for (var i = 0; i < 200; i++) {
    if (done() && engine.endpointFor() != null && engine.status.value.state == SpeechEngineState.running) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
