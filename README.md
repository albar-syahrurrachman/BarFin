# BarFin (Monorepo)

Aplikasi pencatatan keuangan pribadi modern & profesional karya Albar Syahrurrachman, terintegrasi dengan Supabase Backend dan Next.js Web Admin Dashboard.

---

## 📁 Struktur Monorepo

```text
BarFin/
├── BarFin_mobile/         # Aplikasi Mobile (Flutter Android & iOS)
│   ├── android/
│   ├── ios/
│   ├── lib/               # Kode sumber Flutter
│   ├── test/              # 32 widget & unit tests
│   ├── pubspec.yaml
│   └── ...
├── BarFin_web/            # Web Admin Dashboard (Next.js 16 + Tailwind CSS v4)
│   ├── src/
│   │   └── app/           # Admin Dashboard Pages
│   ├── package.json
│   ├── supabase_admin_setup.sql
│   └── ...
├── docs/                  # Panduan & arsitektur proyek
├── .gitignore
└── README.md
```

---

## 📱 BarFin Mobile (Flutter)

Aplikasi mobile untuk pengguna mencatat transaksi keuangan, scan struk AI, ekspor laporan Excel, dan status membership PRO.

### Menjalankan Aplikasi Mobile
```bash
cd BarFin_mobile
flutter pub get
flutter run
```

### Pengujian & Analisis
```bash
cd BarFin_mobile
flutter analyze
flutter test
```

### Build APK Rilis
```bash
cd BarFin_mobile
flutter build apk --release
```

---

## 🌐 BarFin Web (Admin Dashboard)

Dashboard admin internal untuk tracking metrik transaksi, manajemen pengguna, aktivasi cepat member PRO WhatsApp, serta monitoring kuota ekspor pengguna gratis.

### Menjalankan Web Admin (Development)
```bash
cd BarFin_web
npm install
npm run dev
```
Akses di browser: `http://localhost:3000`

### Build Web Admin (Production)
```bash
cd BarFin_web
npm run build
```
Deploy gratis dengan 1-klik ke **Vercel**.
