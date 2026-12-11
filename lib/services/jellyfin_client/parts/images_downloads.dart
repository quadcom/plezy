part of '../../jellyfin_client.dart';

mixin _JellyfinImageDownloadMethods on _JellyfinClientInternals {
  /// [cover] is accepted for interface parity and ignored: `maxWidth`/
  /// `maxHeight` already scale the long axis to fit inside the box, so
  /// Jellyfin never overshoots the way Plex's `minSize=1` transcode does.
  @override
  String thumbnailUrl(String? path, {int? width, int? height, bool cover = true}) {
    if (path == null || path.isEmpty) return '';
    final uri = JellyfinImageAbsolutizer.joinUri(baseUrl: connection.baseUrl, urlOrPath: path);
    final params = Map<String, String>.from(uri.queryParameters);
    if (width != null && !params.containsKey('maxWidth') && !params.containsKey('MaxWidth')) {
      params['maxWidth'] = '$width';
    }
    if (height != null && !params.containsKey('maxHeight') && !params.containsKey('MaxHeight')) {
      params['maxHeight'] = '$height';
    }
    params.putIfAbsent('api_key', () => connection.accessToken);
    return uri.replace(queryParameters: params).toString();
  }

  /// Jellyfin doesn't expose an external-URL proxy endpoint comparable to
  /// Plex's `/photo/:/transcode?url=...`. External URLs pass through.
  @override
  String externalImageUrl(String url, {int? width, int? height, bool cover = true}) => url;

  @override
  Future<String?> resolveExternalPlaybackUrl(MediaItem item, {int mediaIndex = 0, String? mediaSourceId}) async {
    // Tracks stream from /Audio/{id}/stream; the URL contract (Static=true,
    // api_key in the query string) is otherwise identical to the video one.
    final isTrack = item.kind == MediaKind.track;
    final bundle = await fetchPlaybackBundle(item.id, sourceIndex: mediaIndex, sourceId: mediaSourceId);
    if (bundle == null) {
      return isTrack
          ? buildAudioDirectStreamUrl(item.id, containerExtension: true)
          : buildDirectStreamUrl(item.id, containerExtension: true);
    }
    final container = bundle.container;
    final pinnedSourceId = bundle.pinnedSourceId;
    // External players get `stream.{container}`: the extension is the only
    // hint they get about the payload, and disc images (ISO) are unplayable
    // for players that can't tell an ISO stream from a plain video file.
    return isTrack
        ? buildAudioDirectStreamUrl(
            item.id,
            container: container,
            mediaSourceId: pinnedSourceId,
            containerExtension: true,
          )
        : buildDirectStreamUrl(item.id, container: container, mediaSourceId: pinnedSourceId, containerExtension: true);
  }

  @override
  Future<DownloadResolution> resolveDownload(
    MediaItem item, {
    int mediaIndex = 0,
    String? mediaSourceId,
    DownloadConversion conversion = DownloadConversion.original,
  }) async {
    final bundle = await fetchPlaybackBundle(item.id, sourceIndex: mediaIndex, sourceId: mediaSourceId);
    final selectedSourceId = bundle?.selectedSourceId;
    final requestedSourceId = mediaSourceId?.trim();
    if (requestedSourceId != null &&
        requestedSourceId.isNotEmpty &&
        selectedSourceId?.toLowerCase() != requestedSourceId.toLowerCase()) {
      throw StateError('Requested Jellyfin download source is no longer available');
    }

    // Tracks download from the audio static-stream endpoint and have no
    // subtitle sidecars to enumerate.
    if (item.kind == MediaKind.track) {
      final audioUrl = buildAudioDirectStreamUrl(
        item.id,
        container: bundle?.container,
        mediaSourceId: bundle?.pinnedSourceId,
      );
      return DownloadResolution(videoUrl: audioUrl, mediaSourceId: selectedSourceId, externalSubtitles: const []);
    }

    // Download quality / Download audio (local/plans/download-quality-and-folder.md): convert
    // only when the file does not already meet the settings.
    final DownloadConversionPlan? plan = bundle == null || conversion.isOriginal
        ? null
        : planDownloadConversion(conversion, jellyfinDownloadSourceFacts(bundle.selectedSource));

    // Direct-stream the selected original file. Jellyfin's `Static=true`
    // skips the transcoder so the byte-for-byte source lands on disk.
    final videoUrl = plan == null
        ? buildDirectStreamUrl(item.id, container: bundle?.container, mediaSourceId: bundle?.pinnedSourceId)
        : _buildDownloadConversionUrl(item.id, bundle!, plan);
    final int? keptAudioIndex = plan == null
        ? null
        : flexibleInt(jellyfinDownloadAudioStream(bundle!.selectedSource)?['Index']);
    if (plan != null) {
      appLogger.i(
        'Download of ${item.id} converted: video ${plan.convertVideo ? plan.quality.name : 'copied'}, '
        'audio ${plan.convertAudio ? plan.audio.name : 'copied'}',
      );
    }

    // External subtitle sidecars are listed in the per-source MediaStreams.
    // PlaybackInfo gives us the canonical view including DeliveryUrl when
    // the server has pre-computed one; fall back to the documented stream
    // URL pattern otherwise. Negotiation is enrichment only: the static
    // stream URL above remains valid without it.
    final subtitles = <DownloadSubtitleSpec>[];
    Map<String, dynamic> playbackInfo;
    try {
      playbackInfo = await getPlaybackInfo(item.id, mediaSourceId: selectedSourceId);
    } catch (error, stackTrace) {
      if (!_canUseJellyfinStaticStreamFallback(error)) rethrow;
      appLogger.w(
        'Jellyfin download subtitle enrichment unavailable; using the static stream',
        error: error,
        stackTrace: stackTrace,
      );
      return DownloadResolution(
        videoUrl: videoUrl,
        mediaSourceId: selectedSourceId,
        externalSubtitlesResolved: false,
        conversion: plan,
        audioStreamIndex: keptAudioIndex,
      );
    }

    final source = _selectDownloadMediaSource(playbackInfo['MediaSources'] as List, selectedSourceId, mediaIndex);
    if (source == null) {
      appLogger.w('Jellyfin download subtitle enrichment returned no usable source; using the static stream');
      return DownloadResolution(
        videoUrl: videoUrl,
        mediaSourceId: selectedSourceId,
        externalSubtitlesResolved: false,
        conversion: plan,
        audioStreamIndex: keptAudioIndex,
      );
    }
    if (source['MediaStreams'] is! List) {
      appLogger.w('Jellyfin download subtitle enrichment returned malformed streams; using the static stream');
      return DownloadResolution(
        videoUrl: videoUrl,
        mediaSourceId: selectedSourceId,
        externalSubtitlesResolved: false,
        conversion: plan,
        audioStreamIndex: keptAudioIndex,
      );
    }

    final streams = source['MediaStreams'] as List;
    final rawMediaSourceId = source['Id'];
    if (rawMediaSourceId != null && rawMediaSourceId is! String) {
      appLogger.w('Jellyfin download subtitle enrichment returned an invalid source id; using the static stream');
      return DownloadResolution(
        videoUrl: videoUrl,
        mediaSourceId: selectedSourceId,
        externalSubtitlesResolved: false,
        conversion: plan,
        audioStreamIndex: keptAudioIndex,
      );
    }
    final subtitleMediaSourceId = rawMediaSourceId as String? ?? item.id;
    for (final raw in streams) {
      if (raw is! Map<String, dynamic>) continue;
      if (raw['Type'] != 'Subtitle') continue;
      final fields = parseJellyfinStreamFields(raw);
      final codec = fields.codec?.toLowerCase();
      // A converted copy drops embedded subtitles, so the text ones are fetched as side
      // files too. Picture subtitles (PGS, VobSub) cannot be, and are lost in that copy.
      final embeddedTextForConversion = plan != null && !fields.isExternalFile && CodecUtils.isTextSubtitleCodec(codec);
      if (!fields.isExternalFile && !embeddedTextForConversion) continue;
      final index = raw['Index'];
      if (index is! int) continue;
      final delivery = fields.isExternalFile ? fields.deliveryUrl : null;
      final streamFile = _segment('Stream.${CodecUtils.getSubtitleExtension(codec)}');
      final url = _withApiKey(
        delivery != null && delivery.isNotEmpty
            ? delivery
            : '/Videos/${_segment(item.id)}/${_segment(subtitleMediaSourceId)}/Subtitles/$index/$streamFile',
      );
      subtitles.add(
        DownloadSubtitleSpec(
          id: index,
          url: url,
          codec: codec,
          language: fields.language,
          languageCode: fields.languageCode,
          forced: fields.isForced,
          displayTitle: fields.displayTitle,
        ),
      );
    }

    return DownloadResolution(
      videoUrl: videoUrl,
      mediaSourceId: selectedSourceId,
      externalSubtitles: subtitles,
      conversion: plan,
      audioStreamIndex: keptAudioIndex,
    );
  }

  String _buildDownloadConversionUrl(String itemId, JellyfinPlaybackBundle bundle, DownloadConversionPlan plan) {
    final caps = downloadPresetCaps(downloadResolutionFor(plan.quality));
    final audio = jellyfinDownloadAudioStream(bundle.selectedSource);
    return buildJellyfinDownloadConversionUrl(
      baseUrl: connection.baseUrl,
      accessToken: connection.accessToken,
      tokenQueryParam: connection.dialect.tokenQueryParam,
      deviceId: connection.deviceId,
      itemId: itemId,
      playSessionId: 'plezy-download-${DateTime.now().microsecondsSinceEpoch}',
      mediaSourceId: bundle.pinnedSourceId,
      audioStreamIndex: flexibleInt(audio?['Index']),
      convertVideo: plan.convertVideo,
      videoBitrateKbps: plan.quality.videoBitrateKbps,
      maxWidth: caps.width,
      maxHeight: caps.height,
      convertAudio: plan.convertAudio,
      audioBitrateKbps: plan.audio.bitrateKbps,
      audioChannels: plan.audio.maxChannels,
    );
  }

  Map<String, dynamic>? _selectDownloadMediaSource(List<dynamic> sources, String? selectedSourceId, int mediaIndex) {
    if (sources.isEmpty) return null;
    final requestedSourceId = selectedSourceId?.trim();
    if (requestedSourceId != null && requestedSourceId.isNotEmpty) {
      for (final source in sources) {
        if (source is! Map<String, dynamic>) continue;
        final sourceId = source['Id'];
        if (sourceId is String && sourceId.toLowerCase() == requestedSourceId.toLowerCase()) {
          return source;
        }
      }
      return null;
    }
    final source = mediaIndex >= 0 && mediaIndex < sources.length ? sources[mediaIndex] : sources.first;
    if (source is! Map<String, dynamic>) return null;
    return source;
  }

  @override
  List<DownloadArtworkSpec> resolveDownloadArtwork(MediaItem item) {
    // Jellyfin paths flow through `_absolutizeImagePath` at the mapper
    // boundary, so artwork fields on the [MediaItem] are already absolute
    // URLs. buildArtworkSpecs strips auth query params from localKey so the
    // storage layer never hashes or persists access tokens.
    return buildArtworkSpecs(item, (path) => path);
  }
}
