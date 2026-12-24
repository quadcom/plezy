// ignore_for_file: invalid_annotation_target
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../utils/json_converters.dart';

part 'remote_command.freezed.dart';
part 'remote_command.g.dart';

enum RemoteCommandType {
  dpadUp,
  dpadDown,
  dpadLeft,
  dpadRight,
  select,
  back,
  contextMenu,

  play,
  pause,
  playPause,
  stop,
  seekForward,
  seekBackward,
  nextTrack,
  previousTrack,
  skipIntro,
  skipCredits,

  volumeUp,
  volumeDown,
  volumeMute,
  volumeSet,

  tabNext,
  tabPrevious,
  tabDiscover,
  tabLibraries,
  tabSearch,
  tabDownloads,
  tabSettings,

  home,
  search,
  subtitles,
  audioTracks,
  qualitySettings,
  fullscreen,

  ping,
  pong,
  deviceInfo,
  disconnect,
  ack,
  syncState,

  /// Appended last on purpose. [RemoteCommand] serialises this enum by INDEX,
  /// so a value inserted anywhere else renumbers every command after it and
  /// mispairs with peers running an older build.
  playMedia,

  /// The host's answer to [playMedia]: `{serverId, ratingKey, ok, reason}`.
  playMediaResult,

  /// A picture tuner request from a remote (PLAN_SHA_104): `{op, id?, ...}`,
  /// op = get | set | step | preset | saveForFilm | forgetFilm | resetAll.
  pictureTuning,

  /// The host's picture tuner state: the answer to every [pictureTuning]
  /// request, and pushed on its own whenever the tuner changes.
  pictureTuningState,

  /// The host's calibration, pushed on its own (auto-calibration.md
  /// Amendment 9): `{runId, state}`, state = preparing | measuring | verifying
  /// | idle. Home Assistant turns the projector's Dynamic Control off on
  /// preparing and puts it back on idle.
  calibrationState,

  /// A remote's answer about the projector: `{runId?, dynamicControl,
  /// restored?, reason?}`.
  calibrationProjector,

  /// The projector as a remote sees it (PLAN_SHA_105), pushed on connect and
  /// on every change: `{pictureMode, pictureModes, dynamicControl, connected}`.
  projectorState,

  /// The host asks a remote to change the projector: `{pictureMode}` or
  /// `{dynamicControl}`; the remote answers with a [projectorState].
  projectorSet,
}

class _RemoteCommandTypeConverter extends IndexedEnumConverter<RemoteCommandType> {
  const _RemoteCommandTypeConverter() : super(RemoteCommandType.values, RemoteCommandType.ping);
}

@freezed
sealed class RemoteCommand with _$RemoteCommand {
  const factory RemoteCommand({
    @JsonKey(name: 't') @_RemoteCommandTypeConverter() required RemoteCommandType type,
    @JsonKey(name: 'd') Map<String, dynamic>? data,
  }) = _RemoteCommand;

  factory RemoteCommand.fromJson(Map<String, dynamic> json) => _$RemoteCommandFromJson(json);
}
