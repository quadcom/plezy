import 'dart:io';

/// Whether [error] is a failed TLS certificate check, as a fresh Windows gives
/// before it has fetched most root certificates: Windows downloads roots on
/// demand for its own programs, but Dart's TLS doesn't trigger that, so a
/// download from an ordinary HTTPS site fails with CERTIFICATE_VERIFY_FAILED
/// (found on the theater PC, 2026-12-22: 23 roots until Windows Update ran).
///
/// The fix is on the machine (Windows Update, or `certutil
/// -generateSSTFromWU`), never skipping the check: callers only use this to
/// say so plainly.
bool isCertificateError(Object error) {
  if (error is HandshakeException) return true;
  final text = error.toString();
  return text.contains('CERTIFICATE_VERIFY_FAILED') ||
      text.contains('HandshakeException') ||
      text.contains('unable to get local issuer certificate');
}
