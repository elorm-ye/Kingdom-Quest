# Android downloads and release signing

The [latest GitHub release](https://github.com/elorm-ye/Kingdom-Quest/releases/latest) contains the universal APK and its SHA-256 checksum. New permanently signed releases also include `update.json`, the manifest consumed by the in-app updater.

CI runs Flutter analysis and tests, builds a release-mode APK, verifies its signature and metadata, and smoke-tests both demo roles on Android. Debug-signed APKs are CI test artifacts only. Publication requires a verified owner-controlled permanent signing key. The workflow rejects a signer change or non-increasing build code.

See [Android in-app updates](ANDROID_UPDATES.md) for setup, usage and safe first-transition notes. Existing preview APKs remain available, but may have a different signer. Do not uninstall to force an incompatible upgrade; preserve local notes, settings, profile data and credentials first.

The public release workflow always builds without live Supabase credentials. In-app public updates are disabled for privately configured backend APKs, to avoid accidentally replacing the live configuration with the demo. For a private live-backend build follow [the README](../README.md).
