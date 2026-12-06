# BarFin

Personal expense tracking platform consisting of a Flutter mobile application and a Next.js landing/admin web portal backed by Supabase and Firebase.

<p>
  <img src="https://img.shields.io/badge/Flutter-Dart_3.x-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Next.js-16.4-000000?style=flat-square&logo=nextdotjs&logoColor=white" alt="Next.js" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase" />
  <img src="https://img.shields.io/badge/Firebase-FCM-FFCA28?style=flat-square&logo=firebase&logoColor=black" alt="Firebase" />
  <img src="https://img.shields.io/badge/License-TODO-lightgrey?style=flat-square" alt="License" />
</p>

## Key Features

- **Mobile Expense Tracking (`BarFin_mobile`):** Record income/expense transactions, categorize entries, view summaries, and export reports to Excel (`.xlsx`).
- **Authentication & Profile Management:** Supabase Auth with email verification, password reset flow, and avatar cropping.
- **Push Notifications:** Firebase Cloud Messaging (`firebase_messaging`) with local notifications and in-app notification screen.
- **Web Portal & Admin Dashboard (`BarFin_web`):** Next.js landing page, privacy policy & terms pages, APK release distribution, and an admin panel with broadcast notification support (`firebase-admin`).

## Tech Stack

- **Mobile:** Flutter, Dart `^3.0.0`, `supabase_flutter`, `firebase_core`, `firebase_messaging`, `flutter_local_notifications`, `excel`
- **Web:** Next.js `16.4.2`, React `19.3.0`, TypeScript `^5`, Tailwind CSS `^4`, `@supabase/supabase-js`, `firebase-admin`, `lucide-react`
- **Database & Auth:** Supabase

## Screenshots

![BarFin Web & Mobile Preview](docs/screenshots/web-landing.jpg)

## Installation & Running

### Web (`BarFin_web`)
1. Clone the repository and navigate to the web app:
   ```bash
   git clone https://github.com/albar-syahrurrachman/BarFin.git
   cd BarFin/BarFin_web
   ```
2. Install dependencies and configure environment variables:
   ```bash
   npm install
   cp .env.example .env.local
   ```
3. Run the development server or production build:
   ```bash
   npm run dev
   ```

### Mobile (`BarFin_mobile`)
1. Navigate to the mobile app:
   ```bash
   cd BarFin/BarFin_mobile
   ```
2. Install Flutter packages and run:
   ```bash
   flutter pub get
   flutter run
   ```

## Project Structure

```text
BarFin/
├── BarFin_mobile/   # Flutter mobile application
├── BarFin_web/      # Next.js web portal & admin dashboard
├── docs/            # SQL setup & documentation
├── scripts/         # Utility scripts
└── .gitignore
```

## License

**TODO:** Add a `LICENSE` file (e.g., MIT or Proprietary).
