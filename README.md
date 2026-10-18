# BarFin

BarFin adalah aplikasi pencatatan keuangan pribadi untuk membantu pengguna mencatat pemasukan dan pengeluaran, mengelola kategori, memantau ringkasan keuangan, dan mengekspor laporan. Produk ini mencakup aplikasi mobile Flutter dan situs web Next.js, dengan Supabase sebagai layanan backend.

## Ikhtisar fitur

- Pencatatan transaksi harian dan pengelompokan kategori.
- Ringkasan dan analisis untuk membantu memahami arus kas.
- Sinkronisasi data akun melalui layanan cloud.
- Fitur Premium, termasuk ekspor laporan Excel dan kustomisasi kategori.
- Unduhan aplikasi Android melalui halaman web BarFin.

## Arsitektur

```text
BarFin/
├── BarFin_mobile/    # Aplikasi mobile Flutter (Android)
├── BarFin_web/       # Situs web Next.js, React, TypeScript, dan Tailwind CSS
├── docs/             # Dokumentasi dan aset pendukung
└── README.md
```

- **Mobile:** Flutter menyediakan antarmuka aplikasi dan pengalaman pencatatan di perangkat.
- **Web:** Next.js menyediakan situs informasi, unduhan, dan halaman pengelolaan web.
- **Backend:** Supabase digunakan untuk autentikasi, database PostgreSQL, dan penyimpanan file.

## Pengembangan lokal

### Prasyarat

- Flutter SDK dan perangkat atau emulator Android.
- Node.js dan npm untuk menjalankan aplikasi web.

### Aplikasi mobile

```bash
cd BarFin_mobile
flutter pub get
flutter run
```

### Situs web

```bash
cd BarFin_web
npm install
npm run dev
```

Situs web tersedia secara lokal di alamat yang ditampilkan oleh Next.js. Jangan menambahkan kredensial, API key, password, atau token ke repositori; gunakan konfigurasi lokal yang dikecualikan dari version control untuk nilai yang memang diperlukan.

## Build APK Android dan rilis ke Supabase

1. Jalankan perintah build split ABI dari direktori mobile:

   ```bash
   cd BarFin_mobile
   flutter build apk --split-per-abi
   ```

2. Ambil file APK hasil kompilasi arm64 di:

   ```text
   BarFin_mobile/build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
   ```

3. Ubah nama file menjadi `BarFin.apk` (ukurannya ringan sekitar 20 MB).
4. Upload atau replace file `BarFin.apk` ke bucket `releases` (public) di Supabase Storage.
5. Link unduhan di landing page otomatis mengarah ke file APK terbaru.

## Privasi dan keamanan

Data aplikasi menggunakan layanan Supabase. Kebijakan akses database, termasuk Row Level Security (RLS), perlu dipertahankan agar data tiap akun hanya dapat diakses sesuai izin. Jangan memasukkan API key, password, token, atau informasi rahasia lainnya ke dalam README maupun source code.

## Kontak resmi

- Email: [albars2020@gmail.com](mailto:albars2020@gmail.com)
- WhatsApp: [+62 819-9060-8817](https://wa.me/6281990608817)
- Instagram: [@with.abey](https://www.instagram.com/with.abey/)

## Hak cipta

© 2026 BarFin by Albar Syahrurrachman. All rights reserved.
