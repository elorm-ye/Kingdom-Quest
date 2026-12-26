# Android downloads and release signing

The [latest GitHub release](https://github.com/elorm-ye/Kingdom-Quest/releases/latest) contains:
- `kingdom-quest.apk`: universal Android installer.
- `kingdom-quest.apk.sha256`: SHA-256 checksum for the APK.

CI runs Flutter analysis and tests, builds a release-mode APK, verifies its signature,
and uploads the build artifact. A successful main build of a new app version publishes a preview
release automatically. A failed build or failing tests will not publish a release.

The preview uses the standard Android debug signing configuration if no owner signing
key is supplied. It is installable but not a production-signed build. A new temporary
key may prevent in-place upgrades. Do not uninstall without preserving important data.

## Publish another preview

Open [Actions → CI](https://github.com/elorm-ye/Kingdom-Quest/actions/workflows/ci.yml), choose
**Run workflow**, and select `main`. A successful run creates a new versioned release
with the APK and checksum. The previous release is retained. The README download
button always points to the latest successfully published release.

## Configure durable owner signing (recommended before broader distribution)

Use an existing Android release key if the app already has one, or generate a new
key and securely back it up. Under repository Settings → Secrets and variables →
Actions → Secrets add:

| Secret | Value |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Base64-encoded private release keystore file |
| `ANDROID_KEYSTORE_PASSWORD` | Keystore password |
| `ANDROID_KEY_ALIAS` | Signing key alias |
| `ANDROID_KEY_PASSWORD` | Key password |

Never commit a private key, password or service-role credential to the repository.
The workflow rejects incomplete signing configuration; it never falls back silently
when some signing secrets are set. It uses owner signing only on main, and deletes
the temporary keystore after the build. Once configured, successful main builds
automatically publish new versioned APKs. Keep the same private signing key for
future updates to preserve install compatibility. The first transition from a test
key to an owner key may require a fresh installation.

See [Flutter Android release signing](https://docs.flutter.dev/deployment/android#sign-the-app).

The public APK is always compiled without live Supabase credentials. To build a private live-backend APK, follow the configuration in [the README](../README.md).
