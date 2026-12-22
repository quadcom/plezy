import 'media_item.dart';

/// Release-format sections of an artist's discography: Albums, Singles & EPs,
/// Live, and Compilations. Declaration order is display order. Jellyfin has
/// no release-format data, so it only ever returns [albums].
enum DiscographyGroupKind { albums, singlesAndEps, live, compilations }

/// One discography section: a [kind] plus the albums it contains, in server
/// order (newest first).
class ArtistDiscographyGroup {
  final DiscographyGroupKind kind;
  final List<MediaItem> items;

  const ArtistDiscographyGroup({required this.kind, required this.items});
}
