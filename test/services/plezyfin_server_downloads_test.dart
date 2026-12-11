import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:plezy/media/server_prepared_downloads.dart';
import 'package:plezy/services/jellyfin_download_conversion.dart';
import 'package:plezy/models/transcode_quality_preset.dart';

import '../test_helpers/backend_client_fixtures.dart';
import '../test_helpers/http_fixtures.dart';

// Plan 86 / PlezyFin PLAN_PFN_141: the /PlezyFin/Downloads routes as Plezy calls them.
void main() {
  test('Info 404 means an older server: the live path stays', () async {
    final client = testJellyfinClient(handler: (_) async => http.Response('', 404));
    addTearDown(client.close);
    expect(await client.serverDownloadsInfo(), isNull);
  });

  test('Info is read once and kept while supported', () async {
    final calls = <String>[];
    final client = testJellyfinClient(
      handler: (request) async {
        calls.add(request.url.path);
        // PlezyFin's real answer is PascalCase (PFN_141 live, 2026-12-11).
        return jsonResponse({'Version': 1, 'MaxJobs': 3, 'KeepDays': 7});
      },
    );
    addTearDown(client.close);
    expect((await client.serverDownloadsInfo())?.maxJobs, 3);
    await client.serverDownloadsInfo();
    expect(calls, ['/PlezyFin/Downloads/Info']);
  });

  test('Prepare sends the whole batch in one call and keeps the order', () async {
    late Map<String, dynamic> body;
    final client = testJellyfinClient(
      handler: (request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/PlezyFin/Downloads/Prepare');
        body = jsonDecode(request.body) as Map<String, dynamic>;
        return jsonResponse({
          'Requests': [
            {'RequestId': '28c21419083d4ac0934fc569c30492ba', 'State': 'queued', 'Position': 1},
            {'RequestId': 'b', 'State': 'original'},
            {'RequestId': '', 'State': 'failed', 'Reason': 'Blu-ray folders cannot be prepared.'},
          ],
        });
      },
    );
    addTearDown(client.close);

    final answers = await client.prepareServerDownloads(const [
      ServerDownloadPrepareItem(
        itemId: 'ep1',
        mediaSourceId: 's1',
        quality: 'p720_3mbps',
        audio: 'stereo',
        audioStreamIndex: 2,
      ),
      ServerDownloadPrepareItem(itemId: 'ep2', quality: 'p720_3mbps', audio: 'stereo'),
      ServerDownloadPrepareItem(itemId: 'disc', quality: 'p720_3mbps', audio: 'stereo'),
    ]);

    expect(body['items'], [
      {'itemId': 'ep1', 'mediaSourceId': 's1', 'quality': 'p720_3mbps', 'audio': 'stereo', 'audioStreamIndex': 2},
      {'itemId': 'ep2', 'quality': 'p720_3mbps', 'audio': 'stereo'},
      {'itemId': 'disc', 'quality': 'p720_3mbps', 'audio': 'stereo'},
    ]);
    expect(answers.map((a) => a.requestId), ['28c21419083d4ac0934fc569c30492ba', 'b', '']);
    expect(answers[1].state, ServerDownloadState.original);
    // Refused before a request existed: failed, no id, the reason kept.
    expect(answers[2].state, ServerDownloadState.failed);
    expect(answers[2].reason, 'Blu-ray folders cannot be prepared.');
  });

  test('status asks for all ids in one call', () async {
    late Uri url;
    final client = testJellyfinClient(
      handler: (request) async {
        url = request.url;
        return jsonResponse({
          'Requests': [
            {'RequestId': 'a', 'State': 'ready', 'SizeBytes': 99, 'Expires': '2026-12-18T21:28:00Z'},
          ],
        });
      },
    );
    addTearDown(client.close);
    final answers = await client.fetchServerDownloads(['a', 'b']);
    expect(url.path, '/PlezyFin/Downloads');
    expect(url.queryParameters['ids'], 'a,b');
    expect(answers.single.sizeBytes, 99);
    expect(answers.single.expires, DateTime.utc(2026, 12, 18, 21, 28));
  });

  test('the file address carries the token so the background downloader can fetch it', () {
    final client = testJellyfinClient();
    addTearDown(client.close);
    final url = Uri.parse(client.serverDownloadFileUrl('req 1'));
    expect(url.path, '/PlezyFin/Downloads/req%201/File');
    expect(url.queryParameters, contains('ApiKey'));
  });

  test('release is a DELETE; an already-gone request counts as released', () async {
    final methods = <String>[];
    final client = testJellyfinClient(
      handler: (request) async {
        methods.add('${request.method} ${request.url.path}');
        return http.Response('', 404);
      },
    );
    addTearDown(client.close);
    await client.releaseServerDownload('a');
    expect(methods, ['DELETE /PlezyFin/Downloads/a']);
  });

  test('480p downloads are capped at 854x480 (agreed with PlezyFin)', () {
    expect(downloadResolutionFor(TranscodeQualityPreset.p480_1_5mbps), '854x480');
    expect(downloadResolutionFor(TranscodeQualityPreset.p720_3mbps), '1280x720');
  });
}
