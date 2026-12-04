/// Fork: sign-in for test builds only, as PlezyFin's hidden `plezy-dev` user (local/plans/dev-login.md,
/// PlezyFin PLAN_PFN_139). Only builds made with `--dart-define=PLEZY_DEV_LOGIN_PW=<password>` carry it;
/// public releases never pass it, so every dev path below folds away at compile time, and
/// `Plezy-keys/release-plezy.ps1` refuses any build whose code holds [devLoginBuildMarker].
library;

/// The test user's password, baked in only by dev builds; empty in every public build.
const String devLoginPassword = String.fromEnvironment('PLEZY_DEV_LOGIN_PW');

/// The server's hidden test user: not admin, all libraries, no delete, requests off, home network only.
const String devLoginUsername = 'plezy-dev';

/// Also sign in by itself on the first screen, for unattended tests (`--dart-define=PLEZY_DEV_LOGIN_AUTO=true`).
const bool devLoginAuto = bool.fromEnvironment('PLEZY_DEV_LOGIN_AUTO');

/// Whether this is a dev-login test build.
const bool isDevLoginBuild = devLoginPassword != '';

/// Text found only in a dev-login build's compiled code; the release script looks for it.
const String devLoginBuildMarker = 'PLEZY-DEV-LOGIN-BUILD';

/// The corner label of a dev-login build, or empty in a public build (so the marker is compiled out there).
const String devBuildLabel = isDevLoginBuild ? 'DEV $devLoginBuildMarker' : '';
