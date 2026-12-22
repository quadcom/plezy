import '../services/settings_service.dart';

/// Whether download UI should be offered at all: only while the viewer has
/// left [SettingsService.enableDownloads] on.
bool downloadsEnabled() => SettingsService.instanceOrNull?.read(SettingsService.enableDownloads) ?? true;
