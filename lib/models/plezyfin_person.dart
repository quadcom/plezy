/// One person on the PlezyFin server, from `GET /PlezyFin/People` (PLAN_PFN_95; Plezy side
/// local/plans/plezyfin-pick-pin.md).
class PlezyFinPickPerson {
  const PlezyFinPickPerson({
    required this.id,
    required this.name,
    this.primaryImageTag,
    this.hasPin = false,
    this.isLocked = false,
    this.lockedUntil,
    this.isAdministrator = false,
    this.isCurrent = false,
  });

  final String id;
  final String name;
  final String? primaryImageTag;
  final bool hasPin;
  final bool isLocked;
  final DateTime? lockedUntil;
  final bool isAdministrator;

  /// The person this device is signed in as.
  final bool isCurrent;

  /// Tolerant read: a row without an id or a name is dropped by [listFromJson].
  static PlezyFinPickPerson? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['Id']?.toString().trim() ?? '';
    final name = raw['Name']?.toString().trim() ?? '';
    if (id.isEmpty || name.isEmpty) return null;
    final tag = raw['PrimaryImageTag']?.toString().trim();
    return PlezyFinPickPerson(
      id: id,
      name: name,
      primaryImageTag: tag == null || tag.isEmpty ? null : tag,
      hasPin: raw['HasPin'] == true,
      isLocked: raw['IsLocked'] == true,
      lockedUntil: parsePlezyFinTime(raw['LockedUntil']),
      isAdministrator: raw['IsAdministrator'] == true,
      isCurrent: raw['IsCurrent'] == true,
    );
  }

  static List<PlezyFinPickPerson> listFromJson(Object? data) {
    final rows = data is List ? data : (data is Map ? data['Items'] : null);
    if (rows is! List) return const [];
    return [for (final row in rows) ?fromJson(row)];
  }

  /// Still locked at [now] (the server's lock ends at [lockedUntil]).
  bool lockedAt(DateTime now) => isLocked && (lockedUntil == null || lockedUntil!.isAfter(now));
}

DateTime? parsePlezyFinTime(Object? raw) {
  if (raw is! String || raw.trim().isEmpty) return null;
  return DateTime.tryParse(raw.trim())?.toLocal();
}

/// What a successful `POST /PlezyFin/People/{id}/Switch` hands back: a fresh token for the chosen person. The
/// token the request was sent with is already signed out by the server.
class PlezyFinSwitchResult {
  const PlezyFinSwitchResult({
    required this.accessToken,
    required this.userId,
    required this.userName,
    this.isAdministrator = false,
    this.primaryImageTag,
  });

  final String accessToken;
  final String userId;
  final String userName;
  final bool isAdministrator;
  final String? primaryImageTag;

  static PlezyFinSwitchResult? fromJson(Object? data) {
    if (data is! Map) return null;
    final token = data['AccessToken']?.toString() ?? '';
    final user = data['User'];
    if (token.isEmpty || user is! Map) return null;
    final id = user['Id']?.toString() ?? '';
    final name = user['Name']?.toString() ?? '';
    if (id.isEmpty || name.isEmpty) return null;
    final policy = user['Policy'];
    final tag = user['PrimaryImageTag']?.toString().trim();
    return PlezyFinSwitchResult(
      accessToken: token,
      userId: id,
      userName: name,
      isAdministrator: policy is Map && policy['IsAdministrator'] == true,
      primaryImageTag: tag == null || tag.isEmpty ? null : tag,
    );
  }
}

/// A refused People call (wrong PIN, locked, not 4 digits, admin without a PIN, unknown person). [message] is the
/// server's own sentence when it sent one.
class PlezyFinPeopleException implements Exception {
  const PlezyFinPeopleException(this.message, {required this.statusCode, this.lockedUntil});

  final String? message;
  final int statusCode;
  final DateTime? lockedUntil;

  bool get isWrongPin => statusCode == 401;
  bool get isLocked => statusCode == 429;

  @override
  String toString() => 'PlezyFinPeopleException($statusCode, $message)';
}
