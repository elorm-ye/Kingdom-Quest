# Kingdom Quest 

A comprehensive, cross-platform youth ministry solution built with **Flutter (Mobile)**, **Next.js (Web)**, and **Supabase (Backend)**. Kingdom Quest provides a safe, sacred space for church communities with support for multi-church architecture, prayer requests, petitions, a spiritual advice center, daily inspiration, community forums, and a robust admin dashboard.

---

## Platform Architecture

The Kingdom Quest platform consists of three main components:

1. **Mobile App (`/`)**: Built with Flutter 3.x, Riverpod, and GoRouter. Designed for both iOS and Android.
2. **Web App & Admin Panel (`/kingdom-quest-web/`)**: Built with Next.js 15, React, and Tailwind CSS. Acts as a member-facing PWA and a role-gated admin management portal.
3. **Backend**: Powered by Supabase (PostgreSQL, Auth, Realtime, Storage, Edge Functions).

## Key Features

### For Youth & Members
- **Authentication**: Email/password and Google OAuth support.
- **Prayer Requests**: Post, view, comment, and track prayer requests.
- **Community Forum**: Safe, anonymous discussions utilizing SHA-256 hashed identifiers to protect user privacy.
- **Advice Center**: Seek spiritual guidance directly from church elders.
- **Daily Inspiration**: Curated devotionals, verses, and testimonies.
- **Events Calendar**: View upcoming church events and RSVP.
- **Notifications**: Real-time alerts powered by Supabase Realtime and Firebase Cloud Messaging (FCM).

### For Admins (Role-gated)
- **Dashboard**: High-level statistics on platform engagement.
- **Moderation**: Ability to review reported forum posts and manage advice requests.
- **Content Publishing**: Create and schedule daily inspiration and global announcements.
- **User Management**: Assign roles and manage community members.

---

## Getting Started

### Prerequisites
- **Flutter SDK**: [Install Flutter](https://docs.flutter.dev/get-started/install)
- **Node.js**: v18+ [Install Node](https://nodejs.org/)
- **Supabase Account**: For production backend deployment.

---

## Demo & Offline Testing Mode (No Backend Required)

The Flutter mobile application includes an **Offline Demo & Quick Test Mode**, allowing developers and testers to immediately evaluate all member and admin features without configuring a live Supabase instance:

1. **Quick Test Buttons on Login Screen**:
   - ** Demo Member**: Click **"Demo Member"** to log in immediately as a regular youth member (`David`). Explore prayer requests, petitions, advice center, sermon notes, daily inspirations, community forum, and user profile.
   - ** Demo Admin**: Click **"Demo Admin"** to log in as an administrator (`Pastor James`). Access the Admin Dashboard, manage users, review petitions, answer advice requests, publish sermon notes & inspirations, and moderate reported forum posts.

2. **Automatic Fallback**:
   - If a live Supabase backend is offline or unconfigured, all authentication attempts and feature providers gracefully fall back to local mock data (`MockDataService`), preventing error screens or crashes.

---

### 1. Supabase Backend Setup (Production)
1. Create a new Supabase project.
2. Run the SQL script found in `lib/core/supabase/supabase_schema.sql` in your Supabase SQL Editor to generate all tables, RLS policies, and triggers.
3. Obtain your `Project URL` and `Anon Key`.

### 2. Running the Flutter App (iOS / Android)
```bash
# From the root directory
flutter pub get

# Run the app with no backend configuration (demo mode)
flutter run

# Or provide public client configuration for the live backend:
flutter run --dart-define=SUPABASE_URL=https://your-project-ref.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=your-publishable-key
```

For a configured APK, pass the same `--dart-define` arguments to `flutter build apk`. Only use the project URL and public publishable (or legacy anon) key; never include a service-role or secret key. No `.env` asset is needed. The CI debug APK runs in demo mode unless the GitHub repository variables `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` are set under Settings → Secrets and variables → Actions → Variables.

### 3. Running the Next.js Web App
```bash
# Navigate to the web directory
cd kingdom-quest-web

# Install dependencies
npm install

# Create a .env.local file and add your Supabase credentials:
# NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
# NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key

# Run the development server
npm run dev
```
Open `http://localhost:3000` in your browser.

---

## Design System

Both the Mobile and Web apps share a unified design token system to ensure strict brand continuity.

- **Primary**: Terracotta (`#B8614A`)
- **Accent**: Burnt Amber (`#C7784E`)
- **Secondary**: Olive Clay (`#7E7458`)
- **Background**: Sand (`#F1E9DC`)
- **Cards**: Linen (`#F8F1E8`)

**Typography**:
- Headers: Bricolage Grotesque
- Body: Schibsted Grotesk

---

## Security & Privacy

- **Row-Level Security (RLS)**: Strictly enforced on every PostgreSQL table via Supabase to prevent data leaks.
- **Anonymity**: Forum identity is preserved using a one-way SHA-256 hash (User ID + Server Salt) which rotates monthly, protecting users while preventing ban-evasion.

---

## Tech Stack Details

- **Mobile**: Flutter, Dart, Riverpod (State), GoRouter (Navigation), supabase_flutter.
- **Web**: Next.js (App Router), React, Tailwind CSS, @supabase/ssr.
- **Push Notifications**: Firebase Cloud Messaging (FCM).
