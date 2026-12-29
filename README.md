<div align="center">

<img src="docs/images/readme-hero.svg" alt="Kingdom Quest — A digital home for youth and church communities" width="100%">

<br>

<a href="https://github.com/elorm-ye/Kingdom-Quest/releases/latest/download/kingdom-quest.apk"><img src="docs/images/download-android.svg" alt="Download the latest Android APK" width="296"></a>

[![Latest release](https://img.shields.io/github/v/release/elorm-ye/Kingdom-Quest?style=flat-square&label=release)](https://github.com/elorm-ye/Kingdom-Quest/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/elorm-ye/Kingdom-Quest/total?style=flat-square&label=downloads)](https://github.com/elorm-ye/Kingdom-Quest/releases)
[![CI](https://img.shields.io/github/actions/workflow/status/elorm-ye/Kingdom-Quest/ci.yml?branch=main&style=flat-square&label=build)](https://github.com/elorm-ye/Kingdom-Quest/actions/workflows/ci.yml)
[![Stars](https://img.shields.io/github/stars/elorm-ye/Kingdom-Quest?style=flat-square&label=stars)](https://github.com/elorm-ye/Kingdom-Quest/stargazers)

[Features](#features) · [Install](#download--install) · [Try the demo](#try-the-demo) · [Developer setup](#developer-setup) · [Roadmap](ROADMAP.md) · [All releases](https://github.com/elorm-ye/Kingdom-Quest/releases)

</div>

# Kingdom Quest

A digital space for young people and church communities to grow in faith, share prayer requests, ask for guidance, and stay connected.

The project includes a Flutter mobile app, a Next.js web app and administration portal, and an optional Supabase backend. The public Android APK is a **standalone demo preview** with sample data; it does not connect to a real congregation.

## Download & install

1. Tap **[Get the Android APK](https://github.com/elorm-ye/Kingdom-Quest/releases/latest/download/kingdom-quest.apk)** above or open [the latest release](https://github.com/elorm-ye/Kingdom-Quest/releases/latest).
2. On your Android phone, open the downloaded `kingdom-quest.apk` file and follow Android's installation prompts. If asked, allow installs from your browser or file manager for this installation.
3. Open **Kingdom Quest**. On the login screen, choose **Demo Member** or **Demo Admin**.

> **Preview builds:** The existing downloadable APK may still be an older development-signed version. Do not uninstall a data-bearing app without safely preserving its local data. Future releases require the owner's permanent signing key, and compatible updates install in place. Each release includes a SHA-256 checksum.

Once the first permanent-signed version is installed, use **Profile → Settings → App updates** (member) or **More → App updates** (admin) to check for, download, verify and install official updates. Public demo APKs do not replace privately configured live-backend builds. See [Android update instructions](docs/ANDROID_UPDATES.md).

If no APK is listed yet, the first build may still be running. Check [GitHub Actions](https://github.com/elorm-ye/Kingdom-Quest/actions/workflows/ci.yml).

## Try the demo

| Choose | Explore |
| --- | --- |
| **Demo Member** | Prayer requests, daily inspiration, petitions, the advice centre, community discussion, events and sermon notes. |
| **Demo Admin** | A sample dashboard, member management, moderation, advice and content-publishing workflows. |

No live account or Supabase credentials are needed to try the demo. The administration account is deliberately limited to mock data; it is not a real church administrator login.

## Features

### For members

- **Prayer and support:** Share prayer requests and petitions; seek spiritual guidance.
- **Daily faith:** Explore Scripture, daily inspiration, testimonies and sermon notes.
- **Community:** Discover discussions, church events, notifications and member profiles.

### For church leaders

- **Community management:** Member roles, reported-content moderation and advice requests.
- **Content tools:** Publish inspiration, sermon notes and announcements.
- **Dashboard:** Review engagement and manage church activity.

Live authentication, synchronization and notifications require a configured and tested backend. See the [roadmap](ROADMAP.md) for the planned platform direction.

## Developer setup

| Component | Technology |
| --- | --- |
| [Mobile app](lib/) | Flutter, Dart, Riverpod, GoRouter |
| [Web app and admin](kingdom-quest-web/) | Next.js, React, Tailwind CSS |
| [Backend schema](lib/core/supabase/supabase_schema.sql) | Supabase Auth, PostgreSQL, RLS and Storage |

### Mobile demo

Install [Flutter](https://docs.flutter.dev/get-started/install) and the Android development tools, then:

```bash
git clone https://github.com/elorm-ye/Kingdom-Quest.git
cd Kingdom-Quest
flutter pub get
flutter run
```

To create a local APK:

```bash
flutter build apk --debug
```

The public release workflow intentionally builds without live credentials. See [Android releases and signing](docs/ANDROID_RELEASES.md).

### Connect a live backend

1. Create a Supabase project.
2. Review and run [the database schema](lib/core/supabase/supabase_schema.sql) in its SQL Editor.
3. Configure the public project URL and publishable (or legacy anon) key:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co \
  --dart-define=SUPABASE_PUBLISHABLE_KEY=your-public-key
```

Use the same build-time arguments with `flutter build apk` for a privately configured APK. Never bundle service-role or secret keys. Review all row-level security policies and auth flows before real community data is added.

### Web app

Install Node.js and navigate to the web project:

```bash
cd kingdom-quest-web
npm install
```

Create a local `.env.local` with your Supabase client configuration:

```dotenv
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-public-key
```

```bash
npm run dev
```

Open `http://localhost:3000`. Web deployment and live backend setup are separate from the downloadable Android demo.

## Development & feedback

```bash
flutter pub get
flutter analyze --no-fatal-infos
flutter test
```

- [Roadmap](ROADMAP.md) — features, platform strategy and brand design.
- [Builds and tests](https://github.com/elorm-ye/Kingdom-Quest/actions) — Android CI status.
- [Report an issue](https://github.com/elorm-ye/Kingdom-Quest/issues/new) — include the device, Android version and steps to reproduce. Avoid posting private church or member information.

The repository's design uses terracotta, burnt amber, olive clay and warm sand, with Bricolage Grotesque and Schibsted Grotesk as its design-system typefaces.
