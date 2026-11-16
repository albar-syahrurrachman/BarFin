import type { Metadata } from "next";
import { Geist, Geist_Mono } from "next/font/google";
import "./globals.css";

const geistSans = Geist({
  variable: "--font-geist-sans",
  subsets: ["latin"],
});

const geistMono = Geist_Mono({
  variable: "--font-geist-mono",
  subsets: ["latin"],
});

export const metadata: Metadata = {
  metadataBase: new URL("https://barfin-admin.vercel.app"),
  title: {
    default: "BarFin — Catatan Keuangan Cerdas & Pembukuan Finansial",
    template: "%s | BarFin",
  },
  description:
    "Kelola keuangan pribadi dan bisnis lebih cerdas, rapi, dan tanpa ribet dengan BarFin. Download BarFin APK resmi untuk Android, catat transaksi harian, split shopping multi-kategori, dan ekspor laporan Excel.",
  keywords: [
    "BarFin",
    "barfin",
    "barfinance",
    "bar fin",
    "aplikasi barfin",
    "barfin apk",
    "catatan keuangan barfin",
    "aplikasi keuangan barfin",
    "aplikasi pencatat pengeluaran",
    "barfin android",
    "albarfin",
  ],
  openGraph: {
    type: "website",
    locale: "id_ID",
    url: "https://barfin-admin.vercel.app",
    siteName: "BarFin",
    title: "BarFin — Catatan Keuangan Cerdas & Pembukuan Finansial",
    description:
      "Kelola keuangan pribadi dan bisnis lebih cerdas, rapi, dan tanpa ribet dengan BarFin. Download BarFin APK resmi untuk Android, catat transaksi harian, split shopping multi-kategori, dan ekspor laporan Excel.",
    images: [
      {
        url: "/app_icon.png",
        alt: "Ikon aplikasi BarFin",
      },
    ],
  },
  twitter: {
    card: "summary_large_image",
    title: "BarFin — Catatan Keuangan Cerdas & Pembukuan Finansial",
    description:
      "Kelola keuangan pribadi dan bisnis lebih cerdas, rapi, dan tanpa ribet dengan BarFin. Download BarFin APK resmi untuk Android, catat transaksi harian, split shopping multi-kategori, dan ekspor laporan Excel.",
    images: [
      {
        url: "/app_icon.png",
        alt: "Ikon aplikasi BarFin",
      },
    ],
  },
  robots: {
    index: true,
    follow: true,
  },
  verification: {
    google: "hyPG4VFLER9PFPMFrSkX4cNG_L8IFQyLdvFJtoIMdL8",
  },
  icons: {
    icon: "/app_icon.png",
    shortcut: "/app_icon.png",
    apple: "/app_icon.png",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="id"
      className={`${geistSans.variable} ${geistMono.variable} h-full antialiased`}
    >
      <body className="min-h-full flex flex-col bg-[#0A1128] text-slate-100">
        {children}
      </body>
    </html>
  );
}
