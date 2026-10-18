# BarFin

<p align="center">
  <img src="BarFin_web/public/logo.png" alt="BarFin Logo" width="100" style="border-radius: 20px;" />
</p>

<p align="center">
  <strong>Aplikasi Pencatatan Keuangan Pribadi yang Modern, Cepat, dan Aman.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter" alt="Flutter" />
  <img src="https://img.shields.io/badge/Next.js-16-black?logo=next.js" alt="Next.js" />
  <img src="https://img.shields.io/badge/Supabase-Backend-3ECF8E?logo=supabase" alt="Supabase" />
  <img src="https://img.shields.io/badge/License-Proprietary-gold" alt="License" />
</p>

---

## 🌟 Tentang BarFin

**BarFin** adalah platform manajemen keuangan personal yang dirancang untuk membantu pengguna mengontrol arus kas, memantau pos pengeluaran harian, serta mengevaluasi kesehatan finansial secara mandiri dengan tampilan antarmuka yang bersih dan intuitif.

### ✨ Fitur Utama
- 📊 **Pencatatan Cepat & Rapi**: Catat pemasukan dan pengeluaran harian dalam hitungan detik.
- 🏷️ **Kategori Finansial Fleksibel**: Pengelompokan pos transaksi berdasarkan kebutuhan (makanan, transportasi, tagihan, tabungan, dll.).
- 📈 **Ringkasan & Analisis Interaktif**: Visualisasi grafik dan ringkasan bulanan untuk memahami pola keuangan.
- 📑 **Ekspor Laporan Excel**: Ekspor rekapitulasi data keuangan ke format `.xlsx` untuk arsip maupun pelaporan.
- 👑 **BarFin PRO**: Fitur keanggotaan premium untuk akses fitur lengkap dan ekspor laporan tanpa batas.

---

## 🏗️ Tech Stack

- **Mobile Client**: [Flutter](https://flutter.dev) (Android & iOS)
- **Web Dashboard**: [Next.js](https://nextjs.org) (React, Tailwind CSS, TypeScript)
- **Backend & Database**: [Supabase](https://supabase.com) (PostgreSQL, Auth, Storage)

---

## 📁 Struktur Repositori

```text
BarFin/
├── BarFin_mobile/    # Source code aplikasi mobile (Flutter)
├── BarFin_web/       # Source code web dashboard (Next.js)
├── docs/             # Dokumentasi aset & template
└── README.md
```

---

## 🚀 Memulai (Panduan Pengembangan)

### Prasyarat
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (versi 3.24 atau lebih baru)
- [Node.js](https://nodejs.org) (versi 18.x atau lebih baru)

### 1. Menjalankan Aplikasi Mobile
```bash
cd BarFin_mobile
flutter pub get
flutter run
```

### 2. Menjalankan Web Dashboard
```bash
cd BarFin_web
npm install
npm run dev
```

---

## 🔒 Privasi & Keamanan

Data pengguna disimpan dan dienkripsi secara aman menggunakan infrastruktur Supabase dengan kebijakan kontrol akses berbasis *Row Level Security (RLS)*. 

---

## 📄 Hak Cipta & Lisensi

Dibuat & dikembangkan oleh **Albar Syahrurrachman**.  
© 2026 BarFin. All rights reserved.
