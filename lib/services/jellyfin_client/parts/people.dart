part of '../../jellyfin_client.dart';

/// PlezyFin's "pick a person + PIN" calls (PLAN_PFN_95; Plezy side local/plans/plezyfin-pick-pin.md). Read when the
/// picker opens; nothing polls ([[dont-hammer-server]]).
mixin _JellyfinPeopleMethods on _JellyfinClientInternals {
  /// `GET /PlezyFin/People`: everyone not disabled, name order. Throws on a plain Jellyfin server (404).
  Future<List<PlezyFinPickPerson>> fetchPlezyFinPeople() async {
    final response = await _http.get('/PlezyFin/People');
    throwIfHttpError(response);
    return PlezyFinPickPerson.listFromJson(response.data);
  }

  /// `POST /PlezyFin/People/{userId}/Switch`. The token this client holds is signed out by the server the moment
  /// this succeeds: the caller must store the returned token before anything else talks to the server.
  Future<PlezyFinSwitchResult> switchPlezyFinPerson(String userId, {String? pin}) async {
    final response = await _http.post('/PlezyFin/People/${_segment(userId)}/Switch', body: {'Pin': ?pin});
    _throwPeopleError(response);
    final result = PlezyFinSwitchResult.fromJson(response.data);
    if (result == null) {
      throw const PlezyFinPeopleException(null, statusCode: 0);
    }
    return result;
  }

  /// `POST /PlezyFin/People/Me/Pin`: set (no [currentPin]) or change the signed-in person's own PIN.
  Future<void> setMyPlezyFinPin({String? currentPin, required String newPin}) async {
    final response = await _http.post('/PlezyFin/People/Me/Pin', body: {'CurrentPin': ?currentPin, 'NewPin': newPin});
    _throwPeopleError(response);
  }

  /// `DELETE /PlezyFin/People/Me/Pin`: remove the signed-in person's own PIN (refused for an administrator).
  Future<void> removeMyPlezyFinPin({required String currentPin}) async {
    final response = await _http.delete('/PlezyFin/People/Me/Pin', body: {'CurrentPin': currentPin});
    _throwPeopleError(response);
  }

  /// Picture of a person, or null when they have none.
  String? plezyFinPersonImageUrl(PlezyFinPickPerson person, {int maxSize = 240}) => jellyfinUserImageUrl(
    baseUrl: connection.baseUrl,
    userId: person.id,
    tag: person.primaryImageTag,
    maxSize: maxSize,
  );

  /// 400/401/403/404/429 carry a sentence for the user ("3 tries left", "locked until ...").
  void _throwPeopleError(MediaServerResponse response) {
    final status = response.statusCode;
    if (const {400, 401, 403, 404, 429}.contains(status)) {
      final data = response.data;
      throw PlezyFinPeopleException(
        plezyFinErrorText(data),
        statusCode: status,
        lockedUntil: data is Map ? parsePlezyFinTime(data['LockedUntil']) : null,
      );
    }
    throwIfHttpError(response);
  }
}
