import 'package:flutter_test/flutter_test.dart';
import 'package:plezy/media/download_conversion.dart';
import 'package:plezy/models/transcode_quality_preset.dart';
import 'package:plezy/services/jellyfin_download_conversion.dart';
import 'package:plezy/services/jellyfin_playback_urls.dart';
import 'package:plezy/services/settings_service.dart';
import 'package:plezy/utils/quality_preset_labels.dart';

// local/plans/download-quality-and-folder.md (plan 85)
void main() {
  const fourK = DownloadSourceFacts(
    videoBitrateKbps: 40000,
    heightPx: 2160,
    audioCodec: 'truehd',
    audioChannels: 8,
    audioBitrateKbps: 4000,
    runtime: Duration(hours: 2),
  );
  const small = DownloadSourceFacts(
    videoBitrateKbps: 2500,
    heightPx: 720,
    audioCodec: 'aac',
    audioChannels: 2,
    audioBitrateKbps: 160,
    runtime: Duration(minutes: 45),
  );

  group('planDownloadConversion', () {
    test('Original + Original downloads the file as it is', () {
      expect(planDownloadConversion(DownloadConversion.original, fourK), isNull);
    });

    test('a smaller quality converts the picture of a bigger file', () {
      final plan = planDownloadConversion(const DownloadConversion(quality: TranscodeQualityPreset.p720_3mbps), fourK)!;
      expect(plan.convertVideo, isTrue);
      expect(plan.convertAudio, isFalse);
      expect(plan.storageTag, 'p720_3mbps');
    });

    test('a file that already fits the quality downloads as it is', () {
      expect(
        planDownloadConversion(const DownloadConversion(quality: TranscodeQualityPreset.p720_3mbps), small),
        isNull,
      );
    });

    test('Stereo converts surround sound and copies the picture at Original quality', () {
      final plan = planDownloadConversion(const DownloadConversion(audio: DownloadAudioFormat.stereo), fourK)!;
      expect(plan.convertVideo, isFalse);
      expect(plan.convertAudio, isTrue);
      expect(plan.storageTag, 'stereo');
    });

    test('Stereo leaves a stereo AAC track alone', () {
      expect(planDownloadConversion(const DownloadConversion(audio: DownloadAudioFormat.stereo), small), isNull);
    });

    test('Surround 5.1 converts TrueHD but keeps AC3 5.1', () {
      const ac3 = DownloadSourceFacts(videoBitrateKbps: 40000, heightPx: 2160, audioCodec: 'ac3', audioChannels: 6);
      const settings = DownloadConversion(audio: DownloadAudioFormat.surround);
      expect(planDownloadConversion(settings, fourK)!.convertAudio, isTrue);
      expect(planDownloadConversion(settings, ac3), isNull);
    });

    test('estimates the size from the target bitrates and running time', () {
      final plan = planDownloadConversion(
        const DownloadConversion(quality: TranscodeQualityPreset.p720_3mbps, audio: DownloadAudioFormat.stereo),
        fourK,
      )!;
      // (3000 + 192) kbps for 2 hours.
      expect(plan.estimatedBytes, (3192 * 1000 / 8 * 7200).round());
    });

    test('no running time means no estimate', () {
      const noRuntime = DownloadSourceFacts(videoBitrateKbps: 40000, heightPx: 2160);
      final plan = planDownloadConversion(
        const DownloadConversion(quality: TranscodeQualityPreset.p720_3mbps),
        noRuntime,
      )!;
      expect(plan.estimatedBytes, isNull);
    });
  });

  test('the short quality list is the one Adrian chose', () {
    expect(downloadQualityChoices, [
      TranscodeQualityPreset.original,
      TranscodeQualityPreset.p1080_8mbps,
      TranscodeQualityPreset.p720_3mbps,
      TranscodeQualityPreset.p480_1_5mbps,
    ]);
  });

  test('downloads default to 720p and Stereo (Adrian, 2026-12-11)', () {
    expect(SettingsService.downloadQualityPreset.defaultValue, TranscodeQualityPreset.p720_3mbps);
    expect(SettingsService.downloadAudioFormat.defaultValue, DownloadAudioFormat.stereo);
  });

  test('a stored tag gives back the settings it was converted with', () {
    expect(DownloadConversion.fromStorageTag(null), DownloadConversion.original);
    expect(DownloadConversion.fromStorageTag('stereo'), const DownloadConversion(audio: DownloadAudioFormat.stereo));
    expect(
      DownloadConversion.fromStorageTag('p720_3mbps+surround'),
      const DownloadConversion(quality: TranscodeQualityPreset.p720_3mbps, audio: DownloadAudioFormat.surround),
    );
    expect(DownloadConversion.fromStorageTag('nonsense'), DownloadConversion.original);
  });

  test('the Downloads tag says what a converted copy is', () {
    expect(downloadConversionLabel(null), isNull);
    expect(downloadConversionLabel('stereo'), 'Stereo');
    expect(downloadConversionLabel('p720_3mbps+stereo'), '720p 3 Mbps · Stereo');
    expect(downloadConversionLabel('p1080_8mbps'), '1080p 8 Mbps');
  });

  group('Jellyfin source facts', () {
    final source = <String, dynamic>{
      'Id': 'src1',
      'Bitrate': 45000000,
      'RunTimeTicks': 72000000000, // 2 hours
      'DefaultAudioStreamIndex': 2,
      'MediaStreams': [
        {'Type': 'Video', 'Index': 0, 'Height': 2160, 'BitRate': 40000000},
        {'Type': 'Audio', 'Index': 1, 'Codec': 'aac', 'Channels': 2, 'IsDefault': true},
        {'Type': 'Audio', 'Index': 2, 'Codec': 'truehd', 'Channels': 8, 'BitRate': 4000000},
        {'Type': 'Subtitle', 'Index': 3, 'Codec': 'subrip'},
      ],
    };

    test('reads the picture, the default sound track and the running time', () {
      final facts = jellyfinDownloadSourceFacts(source);
      expect(facts.videoBitrateKbps, 40000);
      expect(facts.heightPx, 2160);
      expect(facts.audioCodec, 'truehd');
      expect(facts.audioChannels, 8);
      expect(facts.runtime, const Duration(hours: 2));
    });

    test('falls back to the default-flagged track without DefaultAudioStreamIndex', () {
      final copy = Map<String, dynamic>.of(source)..remove('DefaultAudioStreamIndex');
      expect(jellyfinDownloadAudioStream(copy)?['Index'], 1);
    });

    test('preset caps come from the resolution string', () {
      expect(downloadPresetCaps('1280x720'), (width: 1280, height: 720));
      expect(downloadPresetCaps(null), (width: null, height: null));
    });
  });

  group('converted download URL', () {
    Map<String, String> query(String url) => Uri.parse(url).queryParameters;

    test('picture converted, sound copied', () {
      final url = buildJellyfinDownloadConversionUrl(
        baseUrl: 'https://jf.example.test',
        accessToken: 'tok',
        tokenQueryParam: 'api_key',
        deviceId: 'dev',
        itemId: 'item 1',
        playSessionId: 'plezy-download-1',
        mediaSourceId: 'src1',
        audioStreamIndex: 2,
        convertVideo: true,
        videoBitrateKbps: 3000,
        maxWidth: 1280,
        maxHeight: 720,
        convertAudio: false,
      );
      expect(Uri.parse(url).path, '/Videos/item%201/stream.mkv');
      final q = query(url);
      expect(q['Static'], 'false');
      expect(q['api_key'], 'tok');
      expect(q['MediaSourceId'], 'src1');
      expect(q['VideoCodec'], 'h264');
      expect(q['VideoBitrate'], '3000000');
      expect(q['MaxHeight'], '720');
      expect(q['AudioCodec'], 'copy');
      expect(q['AudioStreamIndex'], '2');
      expect(q.containsKey('AudioChannels'), isFalse);
      expect(q['SubtitleMethod'], 'Drop');
    });

    test('picture copied, sound downmixed to stereo', () {
      final q = query(
        buildJellyfinDownloadConversionUrl(
          baseUrl: 'https://jf.example.test',
          accessToken: 'tok',
          tokenQueryParam: 'api_key',
          deviceId: 'dev',
          itemId: 'item',
          playSessionId: 'p',
          convertVideo: false,
          convertAudio: true,
          audioBitrateKbps: 192,
          audioChannels: 2,
        ),
      );
      expect(q['VideoCodec'], 'copy');
      expect(q.containsKey('VideoBitrate'), isFalse);
      expect(q['AudioCodec'], 'aac');
      expect(q['AudioChannels'], '2');
      expect(q['AudioBitrate'], '192000');
    });
  });
}
