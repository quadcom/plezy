import 'picture_tuning_catalog.dart';

/// What kind of picture is playing; each preset keeps a separate set of values
/// per kind, because a tone curve tuned for HDR can spoil an SDR film
/// (local/plans/tone-map-tuner.md, "Separate presets per content type").
enum PictureContentType {
  sdr,
  hdr,
  hdr10Plus,
  dolbyVision;

  static PictureContentType? tryParse(String? name) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return null;
  }
}

/// Works out the content type from mpv's own properties, read after the first
/// frame: `video-params/gamma`, `current-tracks/video/dolby-vision-profile`
/// and `video-params/scene-max-r/g/b`.
PictureContentType detectPictureContentType({
  required String? gamma,
  required String? dolbyVisionProfile,
  required List<String?> sceneMax,
}) {
  final profile = int.tryParse(dolbyVisionProfile ?? '');
  if (profile != null && const {5, 8, 9}.contains(profile)) return PictureContentType.dolbyVision;
  final transfer = gamma?.trim().toLowerCase();
  if (transfer != 'pq' && transfer != 'hlg') return PictureContentType.sdr;
  final hasSceneMax = sceneMax.any((value) => (double.tryParse(value ?? '') ?? 0) > 0);
  if (hasSceneMax) return PictureContentType.hdr10Plus;
  return PictureContentType.hdr;
}

/// One named preset: the values the user set, per content type. Only rows the
/// user moved off "not set" are stored.
class PictureTuningPreset {
  final Map<PictureContentType, Map<String, String>> values;

  const PictureTuningPreset([this.values = const {}]);

  Map<String, String> valuesFor(PictureContentType type) => values[type] ?? const {};

  PictureTuningPreset withValues(PictureContentType type, Map<String, String> next) {
    final copy = {for (final entry in values.entries) entry.key: entry.value};
    if (next.isEmpty) {
      copy.remove(type);
    } else {
      copy[type] = Map.unmodifiable(next);
    }
    return PictureTuningPreset(Map.unmodifiable(copy));
  }

  bool get isEmpty => values.values.every((v) => v.isEmpty);

  Map<String, Object?> toJson() => {
    for (final entry in values.entries)
      if (entry.value.isNotEmpty) entry.key.name: Map<String, String>.of(entry.value),
  };

  static PictureTuningPreset fromJson(Object? raw) {
    if (raw is! Map) return const PictureTuningPreset();
    final out = <PictureContentType, Map<String, String>>{};
    for (final entry in raw.entries) {
      final type = PictureContentType.tryParse(entry.key?.toString());
      final props = entry.value;
      if (type == null || props is! Map) continue;
      final clean = <String, String>{};
      for (final prop in props.entries) {
        final key = prop.key?.toString();
        final value = prop.value;
        // Only properties the tuner owns: a hand-edited or older file can never
        // smuggle an arbitrary mpv command through the preset store.
        if (key == null || value == null || !pictureTuningProperties.contains(key)) continue;
        clean[key] = value.toString();
      }
      if (clean.isNotEmpty) out[type] = Map.unmodifiable(clean);
    }
    return PictureTuningPreset(Map.unmodifiable(out));
  }
}

/// Values saved for one film with "Save for this film" (plan 93 Amendment 3),
/// keyed by the item's global key. Kept apart from the named presets on
/// purpose: they never show in the preset list (Adrian, 2026-12-22: "The list
/// could grow to ridiculous levels"); the only place they surface is that
/// film's own panel. The oldest are dropped past [maxFilms].
/// What "Save for this film" keeps (plan 95 Amendment 6): only the values
/// that differ from the film's content-type preset, and never a calibration
/// LUT - so a later calibration still reaches the film, and the film's entry
/// holds only what the user really changed for it.
Map<String, String> filmValuesToKeep(Map<String, String> edits, Map<String, String> preset) => {
  for (final entry in edits.entries)
    if (entry.key != calibrationLutProperty && preset[entry.key] != entry.value) entry.key: entry.value,
};

class PictureTuningFilmSettings {
  static const int maxFilms = 500;

  /// Item key -> the tuner values for that film, oldest first.
  final Map<String, Map<String, String>> films;

  const PictureTuningFilmSettings([this.films = const {}]);

  static const empty = PictureTuningFilmSettings();

  Map<String, String> valuesFor(String? itemKey) => itemKey == null ? const {} : films[itemKey] ?? const {};

  bool has(String? itemKey) => itemKey != null && (films[itemKey]?.isNotEmpty ?? false);

  /// Stores [values] for [itemKey] (newest last); empty values forget the film.
  PictureTuningFilmSettings withFilm(String itemKey, Map<String, String> values) {
    final copy = <String, Map<String, String>>{
      for (final entry in films.entries)
        if (entry.key != itemKey) entry.key: entry.value,
    };
    if (values.isNotEmpty) copy[itemKey] = Map.unmodifiable(values);
    while (copy.length > maxFilms) {
      copy.remove(copy.keys.first);
    }
    return PictureTuningFilmSettings(Map.unmodifiable(copy));
  }

  PictureTuningFilmSettings without(String itemKey) => withFilm(itemKey, const {});

  Map<String, Object?> toJson() => {for (final entry in films.entries) entry.key: Map<String, String>.of(entry.value)};

  static PictureTuningFilmSettings fromJson(Object? raw) {
    if (raw is! Map) return empty;
    final out = <String, Map<String, String>>{};
    for (final entry in raw.entries) {
      final key = entry.key?.toString();
      final props = entry.value;
      if (key == null || key.isEmpty || props is! Map) continue;
      final clean = <String, String>{};
      for (final prop in props.entries) {
        final name = prop.key?.toString();
        final value = prop.value;
        // Same guard as the presets: only properties the tuner owns.
        if (name == null || value == null || !pictureTuningProperties.contains(name)) continue;
        clean[name] = value.toString();
      }
      if (clean.isNotEmpty) out[key] = Map.unmodifiable(clean);
    }
    return PictureTuningFilmSettings(Map.unmodifiable(out));
  }
}

/// The device's presets and which one every film uses. A device setting, not an
/// account preference: the theater PC's look must never reach a laptop.
class PictureTuningPresets {
  static const String defaultPresetName = 'Theater';

  final String active;
  final Map<String, PictureTuningPreset> presets;

  const PictureTuningPresets({this.active = defaultPresetName, this.presets = const {}});

  static const empty = PictureTuningPresets();

  PictureTuningPreset get activePreset => presets[active] ?? const PictureTuningPreset();

  /// Names in the order the panel cycles through them; the active one is always
  /// listed even before anything is saved under it.
  List<String> get names {
    final out = presets.keys.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    if (!out.contains(active)) out.insert(0, active);
    return out;
  }

  PictureTuningPresets withActive(String name) => PictureTuningPresets(active: name, presets: presets);

  PictureTuningPresets withPreset(String name, PictureTuningPreset preset) {
    final copy = Map<String, PictureTuningPreset>.of(presets)..[name] = preset;
    return PictureTuningPresets(active: active, presets: Map.unmodifiable(copy));
  }

  Map<String, Object?> toJson() => {
    'active': active,
    'presets': {for (final entry in presets.entries) entry.key: entry.value.toJson()},
  };

  static PictureTuningPresets fromJson(Object? raw) {
    if (raw is! Map) return empty;
    final active = raw['active'];
    final rawPresets = raw['presets'];
    final presets = <String, PictureTuningPreset>{};
    if (rawPresets is Map) {
      for (final entry in rawPresets.entries) {
        final name = entry.key?.toString().trim();
        if (name == null || name.isEmpty) continue;
        presets[name] = PictureTuningPreset.fromJson(entry.value);
      }
    }
    final activeName = active is String && active.trim().isNotEmpty ? active.trim() : defaultPresetName;
    return PictureTuningPresets(active: activeName, presets: Map.unmodifiable(presets));
  }
}

/// Projector picture modes saved for single films (PLAN_SHA_105 Stage 4):
/// item key -> the mode's name, oldest first, capped like the film values.
class FilmProjectorModes {
  const FilmProjectorModes([this.films = const {}]);

  static const empty = FilmProjectorModes();

  final Map<String, String> films;

  String? modeFor(String? itemKey) => itemKey == null ? null : films[itemKey];

  /// Stores [mode] for [itemKey] (newest last); null forgets it.
  FilmProjectorModes withFilm(String itemKey, String? mode) {
    final copy = <String, String>{
      for (final e in films.entries)
        if (e.key != itemKey) e.key: e.value,
    };
    if (mode != null && mode.isNotEmpty) copy[itemKey] = mode;
    while (copy.length > PictureTuningFilmSettings.maxFilms) {
      copy.remove(copy.keys.first);
    }
    return FilmProjectorModes(Map.unmodifiable(copy));
  }

  Map<String, Object?> toJson() => Map<String, String>.of(films);

  static FilmProjectorModes fromJson(Object? raw) {
    if (raw is! Map) return empty;
    return FilmProjectorModes(
      Map.unmodifiable({
        for (final e in raw.entries)
          if (e.key != null && e.value != null && e.value.toString().isNotEmpty) e.key.toString(): e.value.toString(),
      }),
    );
  }
}
