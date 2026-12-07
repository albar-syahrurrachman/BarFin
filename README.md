# BarFin

Personal expense tracking app with Flutter mobile, Next.js web portal, and Supabase.

<p>
  <img src="https://img.shields.io/badge/Flutter-Dart_3.x-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Next.js-16.4-000000?style=flat-square&logo=nextdotjs&logoColor=white" alt="Next.js" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase" />
  <img src="https://img.shields.io/badge/Firebase-FCM-FFCA28?style=flat-square&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/License-TODO-lightgrey?style=flat-square" alt="License" />
</p>

## Key Features

- **Mobile Expense Tracking (`BarFin_mobile`):** Record income and expense transactions, categorize entries, view summaries, and export reports to Excel (`.xlsx`).
- **Authentication & Profile Management:** Supabase Auth with email verification, password reset flow, and avatar cropping.
- **Push Notifications:** Firebase Cloud Messaging (`firebase_messaging`) with local notifications and an in-app notification screen.
- **Web Portal & Admin Dashboard (`BarFin_web`):** Next.js landing page, privacy policy and terms pages, APK release distribution, and an admin panel with broadcast notification support (`firebase-admin`).

## Tech Stack

- **Mobile:** Flutter, Dart `^3.0.0`, `supabase_flutter`, `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `excel`
- **Web:** Next.js `16.4.2`, React `19.3.0`, TypeScript `^5`, Tailwind CSS `^4`, `@supabase/supabase-js`, `firebase-admin`, `lucide-react`
- **Database & Auth:** Supabase

## Screenshots

![BarFin Web & Mobile Preview](docs/screenshots/web-landing.jpg)

> **TODO:** Add mobile application screenshots in `docs/screenshots/*.png`.

## Getting Started

### Prerequisites

- Node.js & npm (for `BarFin_web`)
- Flutter SDK (`Dart ^3.0.0`) and Android Studio / Xcode (for `BarFin_mobile`)
- A Supabase project and a Firebase project

### Database Setup (Supabase)

Run the SQL setup scripts from `docs/` (`supabase_announcements_setup.sql`, `supabase_features_update.sql`) and `BarFin_web/supabase_admin_setup.sql` in your Supabase SQL Editor.

### Web (`BarFin_web`)

1. Clone the repository and navigate to the web directory:
   ```bash
   git clone https://github.com/albar-syahrurrachman/BarFin.git
   cd BarFin/BarFin_web
   ```
2. Install dependencies and configure environment variables:
   ```bash
   npm install
   cp .env.example .env.local
   ```
   Fill in `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` in `.env.local`.
3. Start the development server or build for production:
   ```bash
   npm run dev
   ```

### Mobile (`BarFin_mobile`)

1. Navigate to the mobile directory and place your `google-services.json` in `android/app/`:
   ```bash
   cd BarFin/BarFin_mobile
   flutter pub get
   flutter run
   ```

## Project Structure

```text
BarFin/
├── docs/
│   ├── screenshots/     # Documentation screenshots
│   └── *.sql            # Supabase SQL setup scripts
├── BarFin_mobile/       # Flutter mobile application
├── BarFin_web/          # Next.js web portal & admin dashboard
├── scripts/             # Utility scripts
└── .gitignore
```

## Author

- **Albar Syahrurrachman**
- Portfolio: https://albar-portofolio.netlify.app
- LinkedIn: https://www.linkedin.com/in/albar-syahrurrachman-3a4474454

## License

TODO: add a license
