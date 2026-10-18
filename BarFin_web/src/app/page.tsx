'use client';

import Image from 'next/image';
import { useEffect, useState } from 'react';
import {
  ArrowDown,
  ArrowRight,
  BadgeCheck,
  Banknote,
  Bell,
  Calendar,
  Check,
  ChevronDown,
  ChevronLeft,
  ChevronRight,
  CreditCard,
  Download,
  FileSpreadsheet,
  Home,
  Layers,
  Mail,
  Menu,
  Plus,
  Receipt,
  ShieldCheck,
  ShoppingBag,
  SlidersHorizontal,
  User,
  Utensils,
  Wallet,
  Wifi,
  X,
} from 'lucide-react';

const DEFAULT_SUPABASE_APK_URL =
  'https://ywmodspxtqpgdevdyzfm.supabase.co/storage/v1/object/public/releases/BarFin.apk';

const FALLBACK_VERSION = 'v7.11.27';
const FALLBACK_APK_URL =
  process.env.NEXT_PUBLIC_APK_DOWNLOAD_URL || DEFAULT_SUPABASE_APK_URL;
const RELEASE_API_URL =
  'https://api.github.com/repos/AlbarDoang/BarFin/releases/latest';
const WHATSAPP_URL =
  'https://wa.me/6281990608817?text=Halo%20BarFin%2C%20saya%20ingin%20bertanya%20seputar%20aplikasi%20atau%20kerjasama.';
const EMAIL_URL =
  'mailto:albars2020@gmail.com?subject=Pertanyaan%20/%20Kerjasama%20BarFin';
const INSTAGRAM_URL =
  'https://www.instagram.com/with.abey?srtk=MWg5ZnEyM2l1NWI5dQ==';

function WhatsAppIcon({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg
      className={className}
      viewBox="0 0 24 24"
      fill="currentColor"
      aria-hidden="true"
    >
      <path d="M.057 24l1.687-6.163c-1.041-1.804-1.588-3.849-1.587-5.946.003-6.556 5.338-11.891 11.893-11.891 3.181.001 6.167 1.24 8.413 3.488 2.245 2.248 3.481 5.236 3.48 8.414-.003 6.557-5.338 11.892-11.893 11.892-1.99-.001-3.951-.5-5.688-1.448l-6.305 1.654zm6.597-3.807c1.676.995 3.276 1.591 5.392 1.592 5.448 0 9.886-4.434 9.889-9.885.002-5.462-4.415-9.89-9.881-9.892-5.452 0-9.887 4.434-9.889 9.884-.001 2.225.651 3.891 1.746 5.634l-.999 3.648 3.742-.981zm11.387-5.464c-.074-.124-.272-.198-.57-.347-.297-.149-1.758-.868-2.031-.967-.272-.099-.47-.149-.669.149-.198.297-.768.967-.941 1.165-.173.198-.347.223-.644.074-.297-.149-1.255-.462-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.297-.347.446-.521.151-.172.2-.296.3-.495.099-.198.05-.372-.025-.521-.075-.148-.669-1.611-.916-2.206-.242-.579-.487-.501-.669-.51l-.57-.01c-.198 0-.52.074-.792.372s-1.04 1.016-1.04 2.479 1.065 2.876 1.213 3.074c.149.198 2.095 3.2 5.076 4.487.709.306 1.263.489 1.694.626.712.226 1.36.194 1.872.118.571-.085 1.758-.719 2.006-1.413.248-.695.248-1.29.173-1.414z"/>
    </svg>
  );
}

function InstagramIcon({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg
      className={className}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
    >
      <rect width="20" height="20" x="2" y="2" rx="5" ry="5" />
      <path d="M16 11.37A4 4 0 1 1 12.63 8 4 4 0 0 1 16 11.37z" />
      <line x1="17.5" x2="17.51" y1="6.5" y2="6.5" />
    </svg>
  );
}

type ReleaseResponse = {
  tag_name?: string;
  assets?: Array<{
    name: string;
    browser_download_url: string;
  }>;
};

const features = [
  {
    icon: Layers,
    title: 'Multi-Kategori Split Shopping',
    description:
      'Catat belanjaan dengan banyak kategori sekaligus dalam satu kali input struk. Efisien tanpa transaksi berulang.',
  },
  {
    icon: ShieldCheck,
    title: 'Privasi Terisolasi & Aman',
    description:
      'Data keuangan tersimpan aman dengan isolasi ketat per akun di database cloud. Informasi tetap privat milik Anda.',
  },
  {
    icon: FileSpreadsheet,
    title: 'Ekspor Laporan Excel',
    description:
      'Unduh seluruh rekapan transaksi bulanan ke format .xlsx untuk analisis mendalam dan evaluasi anggaran keluarga.',
  },
  {
    icon: SlidersHorizontal,
    title: 'Kustomisasi Kategori Fleksibel',
    description:
      'Atur kategori pemasukan dan pengeluaran sesuai kebiasaan dan gaya hidup finansial Anda dengan ikon yang rapi.',
  },
  {
    icon: Bell,
    title: 'Notifikasi & Pengumuman Sistem',
    description:
      'Terima update fitur terbaru, info perbaikan, serta pengumuman penting langsung di dalam aplikasi secara realtime.',
  },
];

const faqs = [
  {
    question: 'Bagaimana cara menginstall APK BarFin di HP Android?',
    answer:
      'Unduh file APK dari tombol di halaman ini. Setelah selesai, buka notifikasi unduhan lalu pilih Instal. Jika muncul peringatan izin dari browser, pilih izinkan sumber ini untuk melanjutkan proses pemasangan.',
  },
  {
    question: 'Apakah data keuangan saya aman?',
    answer:
      'Data tersimpan di cloud Supabase dengan isolasi akun berbasis Row Level Security (RLS) serta enkripsi transit HTTPS. Akses sepenuhnya privat untuk akun Anda.',
  },
  {
    question: 'Apakah ada biaya langganan bulanan untuk Premium?',
    answer:
      'Tidak ada. Lisensi BarFin Premium adalah sistem sekali bayar untuk akses seumur hidup tanpa tagihan berkala.',
  },
  {
    question: 'Bagaimana jika saya ganti HP?',
    answer:
      'Cukup install BarFin di perangkat baru dan masuk menggunakan akun yang sama. Seluruh data transaksi Anda akan otomatis tersinkronisasi kembali.',
  },
];

function DownloadLink({
  href,
  version,
  className,
  children,
}: {
  href: string;
  version?: string;
  className: string;
  children?: React.ReactNode;
}) {
  return (
    <a
      href={href}
      download="BarFin.apk"
      className={className}
      aria-label={version ? `Unduh BarFin APK versi ${version}` : 'Unduh BarFin APK'}
    >
      {children ? (
        children
      ) : (
        <>
          <span>Unduh BarFin APK ({version})</span>
          <Download size={16} aria-hidden="true" />
        </>
      )}
    </a>
  );
}

export default function LandingPage() {
  const [version, setVersion] = useState(FALLBACK_VERSION);
  const [apkUrl, setApkUrl] = useState(FALLBACK_APK_URL);
  const [isMenuOpen, setIsMenuOpen] = useState(false);

  useEffect(() => {
    const controller = new AbortController();

    async function loadLatestRelease() {
      try {
        const response = await fetch(RELEASE_API_URL, {
          signal: controller.signal,
          headers: { Accept: 'application/vnd.github+json' },
        });
        if (!response.ok) {
          throw new Error(`GitHub Releases returned ${response.status}`);
        }

        const release = (await response.json()) as ReleaseResponse;
        if (!release.tag_name) {
          throw new Error('Latest release did not include a version tag');
        }

        const apk = release.assets?.find((asset) =>
          asset.name.toLowerCase().endsWith('.apk'),
        );
        const rawTag = release.tag_name.startsWith('v')
          ? release.tag_name
          : `v${release.tag_name}`;
        const releaseVersion = rawTag.split('+')[0];

        setVersion(releaseVersion);
        if (apk?.browser_download_url) {
          setApkUrl(apk.browser_download_url);
        }
      } catch {
        // Abaikan jika repositori berstatus privat atau belum ada rilis GitHub publik,
        // tombol akan otomatis menggunakan tautan Supabase Storage yang aman.
      }
    }

    void loadLatestRelease();
    return () => controller.abort();
  }, []);

  const closeMenu = () => setIsMenuOpen(false);

  return (
    <main className="min-h-screen overflow-hidden bg-white text-slate-900">
      <header className="fixed inset-x-0 top-0 z-50 border-b border-blue-500/15 bg-[#071638]/90 backdrop-blur-xl transition-all duration-200">
        <div className="mx-auto flex h-[76px] max-w-7xl items-center justify-between px-5 sm:px-8">
          <a href="#" className="flex items-center gap-3" aria-label="BarFin beranda">
            <Image
              src="/logo.png"
              alt="Logo BarFin"
              width={44}
              height={44}
              className="rounded-xl shadow-md shadow-black/20"
              priority
            />
            <span className="leading-tight">
              <span className="block text-lg font-extrabold tracking-tight text-white">
                BarFin
              </span>
              <span className="block text-[11px] font-medium text-blue-200/70">
                Catatan Keuangan Cerdas
              </span>
            </span>
          </a>

          <nav className="hidden items-center gap-8 text-sm font-semibold text-blue-100/80 lg:flex">
            <a className="transition hover:text-white" href="#fitur">Fitur</a>
            <a className="transition hover:text-white" href="#keunggulan">Keunggulan</a>
            <a className="transition hover:text-white" href="#premium">Paket Premium</a>
            <a className="transition hover:text-white" href="#faq">FAQ</a>
          </nav>

          <DownloadLink
            href={apkUrl}
            version={version}
            className="hidden items-center gap-2 rounded-xl bg-blue-600 px-4 py-2.5 text-sm font-bold text-white shadow-lg shadow-blue-900/40 transition hover:-translate-y-0.5 hover:bg-blue-500 sm:flex"
          />

          <button
            type="button"
            className="rounded-xl border border-blue-400/20 bg-white/5 p-2.5 text-blue-100 transition hover:bg-white/10 lg:hidden"
            aria-label={isMenuOpen ? 'Tutup menu' : 'Buka menu'}
            aria-expanded={isMenuOpen}
            onClick={() => setIsMenuOpen((open) => !open)}
          >
            {isMenuOpen ? <X size={20} /> : <Menu size={20} />}
          </button>
        </div>
        {isMenuOpen && (
          <nav className="border-t border-blue-500/15 bg-[#071638]/95 px-5 py-4 shadow-2xl backdrop-blur-xl lg:hidden">
            <div className="mx-auto flex max-w-7xl flex-col gap-1">
              {[
                ['Fitur', '#fitur'],
                ['Keunggulan', '#keunggulan'],
                ['Paket Premium', '#premium'],
                ['FAQ', '#faq'],
              ].map(([label, href]) => (
                <a
                  key={href}
                  href={href}
                  onClick={closeMenu}
                  className="rounded-lg px-3 py-3 text-sm font-semibold text-blue-100 hover:bg-white/10 hover:text-white"
                >
                  {label}
                </a>
              ))}
              <DownloadLink
                href={apkUrl}
                version={version}
                className="mt-2 flex items-center justify-center gap-2 rounded-xl bg-blue-600 px-4 py-3 text-sm font-bold text-white shadow-md shadow-blue-950/50"
              />
            </div>
          </nav>
        )}
      </header>

      <section className="relative isolate bg-[#071638] pt-[76px] text-white">
        <div className="absolute inset-0 -z-10 bg-[radial-gradient(ellipse_at_75%_25%,rgba(59,130,246,0.35),transparent_42%),radial-gradient(ellipse_at_15%_90%,rgba(37,99,235,0.23),transparent_38%)]" />
        <div className="mx-auto grid min-h-[690px] max-w-7xl items-center gap-14 px-5 py-20 sm:px-8 lg:grid-cols-[1.05fr_0.95fr] lg:py-24">
          <div className="max-w-2xl">
            <div className="mb-7 inline-flex items-center gap-2 rounded-full border border-blue-400/25 bg-blue-500/10 px-4 py-2 text-xs font-semibold tracking-wide text-blue-200 backdrop-blur">
              <span className="h-1.5 w-1.5 rounded-full bg-emerald-400" />
              Aplikasi Keuangan Pribadi &amp; Bisnis
            </div>
            <h1 className="text-4xl leading-[1.12] font-extrabold tracking-tight sm:text-5xl lg:text-[3.7rem]">
              Kelola Keuangan Lebih{' '}
              <span className="bg-gradient-to-r from-blue-300 via-sky-200 to-white bg-clip-text text-transparent">
                Cerdas, Rapi,
              </span>{' '}
              &amp; Tanpa Ribet
            </h1>
            <p className="mt-6 max-w-xl text-base leading-8 text-blue-100/80 sm:text-lg">
              Catat keuangan harian dengan mudah, simpan data secara aman, dan
              kelola belanja dalam banyak kategori sekaligus. Semua yang Anda
              butuhkan untuk lebih mengenal kondisi finansial Anda.
            </p>
            <div className="mt-9 flex flex-col gap-3 sm:flex-row sm:items-center">
              <DownloadLink
                href={apkUrl}
                version={version}
                className="inline-flex items-center justify-center gap-2 rounded-2xl bg-blue-500 px-6 py-4 text-sm font-bold text-white shadow-xl shadow-blue-950/40 transition hover:-translate-y-1 hover:bg-blue-400 sm:text-base"
              />
              <a
                href="#fitur"
                className="inline-flex items-center justify-center gap-2 rounded-2xl border border-white/15 bg-white/5 px-6 py-4 text-sm font-semibold text-white transition hover:bg-white/10"
              >
                Jelajahi fitur <ArrowDown size={17} />
              </a>
            </div>
            <div className="mt-8 flex flex-wrap items-center gap-x-5 gap-y-2 text-xs font-medium text-blue-100/75">
              <span>Gratis diunduh</span>
              <span className="h-1 w-1 rounded-full bg-blue-300/40" />
              <span>Sinkronisasi cloud Supabase</span>
              <span className="h-1 w-1 rounded-full bg-blue-300/40" />
              <span>Lisensi seumur hidup</span>
            </div>
          </div>

          <div className="relative mx-auto flex min-h-[500px] w-full max-w-[540px] items-center justify-center py-6">
            {/* Background Ambient Glows */}
            <div className="absolute h-[380px] w-[380px] rounded-full bg-blue-500/25 blur-3xl" />
            <div className="absolute right-2 top-8 h-28 w-28 rounded-full border border-blue-400/10" />
            <div className="absolute bottom-4 left-4 h-16 w-16 rounded-full border border-blue-400/10" />

            {/* Smartphone Device Container */}
            <div className="relative z-10 w-[306px] rounded-[2.85rem] border-[8px] border-slate-900 bg-slate-950 p-1.5 shadow-[0_25px_60px_-15px_rgba(0,0,0,0.7),0_0_50px_rgba(37,99,235,0.25)] ring-1 ring-white/20 transition duration-500 hover:-translate-y-2">
              {/* Hardware Side Buttons */}
              <div className="absolute -left-[11px] top-24 h-9 w-[3px] rounded-l-sm bg-slate-700" />
              <div className="absolute -left-[11px] top-36 h-9 w-[3px] rounded-l-sm bg-slate-700" />
              <div className="absolute -right-[11px] top-28 h-12 w-[3px] rounded-r-sm bg-slate-700" />

              {/* Screen Glass Reflection Overlay */}
              <div className="pointer-events-none absolute inset-1.5 z-30 rounded-[2.2rem] bg-gradient-to-tr from-transparent via-white/[0.03] to-white/[0.08]" />

              <div className="relative overflow-hidden rounded-[2.25rem] bg-[#F8FAFC] text-slate-900 select-none">
                {/* Header with blue gradient */}
                <div className="rounded-b-[2rem] bg-gradient-to-b from-[#2563EB] to-[#3B82F6] px-4 pt-2.5 pb-4 text-white">
                  {/* Status Bar */}
                  <div className="flex items-center justify-between px-1 text-[10px] font-medium text-white/90">
                    <span>03.39</span>
                    {/* Front Camera Punch-hole */}
                    <div className="h-2 w-2 rounded-full bg-slate-950/80 ring-1 ring-white/20" />
                    <div className="flex items-center gap-1.5 text-[10px]">
                      <Wifi size={11} strokeWidth={2.5} />
                      <span className="text-[9px] font-bold">83%</span>
                    </div>
                  </div>

                  {/* App Bar / Greeting */}
                  <div className="mt-2.5 flex items-center justify-between">
                    <div className="flex items-center gap-2.5">
                      <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-white/20 shadow-xs backdrop-blur-xs">
                        <Wallet size={16} className="text-white" />
                      </div>
                      <div>
                        <p className="text-xs font-bold leading-tight">Halo, Albar 👋</p>
                        <p className="text-[9px] text-blue-100">Catatan Keuangan BarFin</p>
                      </div>
                    </div>
                    <div className="flex items-center gap-1.5">
                      <div className="flex h-7 w-7 items-center justify-center rounded-xl bg-white/20 shadow-xs backdrop-blur-xs">
                        <Bell size={12} className="text-white" />
                      </div>
                      <div className="flex h-7 w-7 items-center justify-center rounded-xl bg-white/20 shadow-xs backdrop-blur-xs">
                        <Download size={12} className="text-white" />
                      </div>
                    </div>
                  </div>

                  {/* Balance Card */}
                  <div className="mt-3.5 rounded-2xl bg-white p-3.5 shadow-md shadow-blue-950/15 text-slate-800">
                    <p className="text-[10px] font-medium text-slate-400">Total Saldo</p>
                    <p className="mt-0.5 text-[21px] font-extrabold tracking-tight text-slate-900">Rp 1.135.000</p>
                    <div className="my-2.5 h-px bg-slate-100" />
                    <div className="grid grid-cols-2 divide-x divide-slate-100">
                      <div>
                        <p className="text-[9px] text-slate-400">Pemasukan</p>
                        <p className="mt-0.5 text-xs font-bold text-emerald-500">Rp 1.200.000</p>
                      </div>
                      <div className="pl-3">
                        <p className="text-[9px] text-slate-400">Pengeluaran</p>
                        <p className="mt-0.5 text-xs font-bold text-rose-500">Rp 65.000</p>
                      </div>
                    </div>
                  </div>
                </div>

                {/* Body Content */}
                <div className="px-3.5 pt-2.5 pb-2">
                  {/* Date Selector */}
                  <div className="flex items-center justify-between rounded-xl border border-slate-100/80 bg-white px-3 py-2 shadow-xs">
                    <div className="flex items-center gap-2">
                      <ChevronLeft size={13} className="text-slate-400" />
                      <span className="text-[11px] font-bold text-slate-800">Oktober 2026</span>
                      <ChevronRight size={13} className="text-slate-400" />
                    </div>
                    <div className="flex items-center gap-2">
                      <div className="h-3.5 w-px bg-slate-200" />
                      <Calendar size={13} className="text-blue-500" />
                    </div>
                  </div>

                  {/* Section Title */}
                  <div className="mt-3 flex items-center justify-between px-0.5">
                    <span className="text-xs font-bold text-slate-800">Transaksi</span>
                    <span className="text-[10px] text-slate-400">3 catatan</span>
                  </div>

                  {/* Daily Subheader */}
                  <div className="mt-1 flex items-center justify-between px-0.5">
                    <span className="text-[10px] font-medium text-slate-600">Hari Ini</span>
                    <span className="text-[10px] font-semibold text-emerald-500">+Rp 1.135.000</span>
                  </div>

                  {/* Transaction Items */}
                  <div className="mt-1.5 space-y-1.5">
                    {/* Item 1 */}
                    <div className="flex items-center justify-between rounded-xl border border-slate-100/80 bg-white p-2.5 shadow-xs">
                      <div className="flex items-center gap-2.5">
                        <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-amber-50 text-amber-600">
                          <Utensils size={13} />
                        </div>
                        <div>
                          <p className="text-[11px] font-bold text-slate-800 leading-tight">Beli Mie Ayam</p>
                          <p className="text-[9px] text-slate-400">Makanan &amp; Minuman</p>
                        </div>
                      </div>
                      <span className="text-[11px] font-bold text-rose-500">-Rp 15.000</span>
                    </div>

                    {/* Item 2 */}
                    <div className="flex items-center justify-between rounded-xl border border-slate-100/80 bg-white p-2.5 shadow-xs">
                      <div className="flex items-center gap-2.5">
                        <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-pink-50 text-pink-500">
                          <ShoppingBag size={13} />
                        </div>
                        <div>
                          <p className="text-[11px] font-bold text-slate-800 leading-tight">Beli Parfum</p>
                          <p className="text-[9px] text-slate-400">Belanja</p>
                        </div>
                      </div>
                      <span className="text-[11px] font-bold text-rose-500">-Rp 50.000</span>
                    </div>

                    {/* Item 3 */}
                    <div className="flex items-center justify-between rounded-xl border border-slate-100/80 bg-white p-2.5 shadow-xs">
                      <div className="flex items-center gap-2.5">
                        <div className="flex h-8 w-8 items-center justify-center rounded-xl bg-emerald-50 text-emerald-600">
                          <Banknote size={13} />
                        </div>
                        <div>
                          <p className="text-[11px] font-bold text-slate-800 leading-tight">Hasil Gajian</p>
                          <p className="text-[9px] text-slate-400">Gaji</p>
                        </div>
                      </div>
                      <span className="text-[11px] font-bold text-emerald-500">+Rp 1.200.000</span>
                    </div>
                  </div>

                  {/* FAB Button */}
                  <div className="mt-2.5 flex justify-end">
                    <div className="inline-flex items-center gap-1.5 rounded-2xl bg-gradient-to-r from-blue-600 to-indigo-600 px-3 py-1.5 text-[10px] font-semibold text-white shadow-md shadow-blue-500/30">
                      <Plus size={12} strokeWidth={2.5} />
                      Tambah Transaksi
                    </div>
                  </div>
                </div>

                {/* Bottom Navigation */}
                <div className="border-t border-slate-100 bg-white px-6 pt-2 pb-1.5">
                  <div className="flex items-center justify-around">
                    <div className="flex flex-col items-center gap-0.5 text-blue-600">
                      <Home size={14} className="fill-blue-600 text-blue-600" />
                      <span className="text-[9px] font-bold">Beranda</span>
                    </div>
                    <div className="flex flex-col items-center gap-0.5 text-slate-400">
                      <User size={14} />
                      <span className="text-[9px] font-medium">Profil</span>
                    </div>
                  </div>
                  {/* Android Home indicator bar */}
                  <div className="mt-2 flex justify-center">
                    <div className="h-1 w-20 rounded-full bg-slate-900" />
                  </div>
                </div>
              </div>
            </div>

            {/* Floating Badges (Offset outside the phone frame so they frame it without blocking contents) */}
            <div className="absolute -left-2 top-14 z-20 hidden animate-[barfin-float_5s_ease-in-out_infinite] items-center gap-2 rounded-2xl border border-white/60 bg-white/95 px-3.5 py-2.5 text-xs font-bold text-slate-800 shadow-xl shadow-blue-950/20 backdrop-blur sm:flex sm:-left-8">
              <span className="flex h-6 w-6 items-center justify-center rounded-lg bg-blue-50 text-[#1E3A8A]">
                <Layers size={13} />
              </span>
              Mode Multi-Kategori
            </div>
            <div className="absolute -right-2 bottom-4 z-20 hidden animate-[barfin-float_6s_ease-in-out_infinite] items-center gap-2 rounded-2xl border border-white/60 bg-white/95 px-3.5 py-2.5 text-xs font-bold text-slate-800 shadow-xl shadow-blue-950/20 backdrop-blur sm:flex sm:-right-8">
              <span className="flex h-6 w-6 items-center justify-center rounded-lg bg-emerald-50 text-emerald-600">
                <BadgeCheck size={14} />
              </span>
              Member Premium Aktif
            </div>
          </div>
        </div>
        <div className="absolute bottom-0 left-0 h-px w-full bg-gradient-to-r from-transparent via-blue-300/30 to-transparent" />
      </section>

      <section id="keunggulan" className="border-b border-slate-100 bg-white">
        <div className="mx-auto grid max-w-7xl gap-5 px-5 py-8 sm:grid-cols-3 sm:px-8 lg:py-10">
          {[
            [ShieldCheck, 'Privasi Terjamin', 'Akses data eksklusif terenkripsi untuk akun Anda'],
            [Receipt, 'Pencatatan Rapi', 'Pemasukan, pengeluaran & split belanja dalam satu tempat'],
            [CreditCard, 'Lisensi Sekali Bayar', 'Nikmati seluruh fitur premium tanpa biaya bulanan'],
          ].map(([Icon, title, description]) => (
            <div key={title as string} className="flex items-center gap-4 rounded-2xl px-4 py-3">
              <span className="rounded-xl border border-blue-100 bg-blue-50 p-3 text-[#1E3A8A]">
                <Icon size={20} />
              </span>
              <span>
                <span className="block text-sm font-bold text-slate-900">{title as string}</span>
                <span className="mt-0.5 block text-xs text-slate-500">{description as string}</span>
              </span>
            </div>
          ))}
        </div>
      </section>

      <section id="fitur" className="bg-[#F8FAFF] px-5 py-20 sm:px-8 lg:py-24">
        <div className="mx-auto max-w-7xl">
          <div className="mx-auto mb-12 max-w-2xl text-center">
            <span className="text-xs font-extrabold tracking-[0.2em] text-blue-700 uppercase">Fitur Lengkap</span>
            <h2 className="mt-4 text-3xl font-extrabold tracking-tight text-[#102454] sm:text-4xl">
              Keuangan lebih teratur, hidup lebih tenang
            </h2>
            <p className="mt-4 leading-7 text-slate-600">
              Dirancang untuk mempermudah pencatatan keuangan sehari-hari dan mendukung keputusan finansial yang bijak.
            </p>
          </div>
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
            {features.map(({ icon: Icon, title, description }) => (
              <article key={title} className="group rounded-2xl border border-slate-200/80 bg-white p-6 shadow-[0_8px_30px_-20px_rgba(15,23,42,0.25)] transition duration-300 hover:-translate-y-1 hover:border-blue-200 hover:shadow-xl hover:shadow-blue-900/5">
                <div className="mb-5 inline-flex rounded-2xl border border-blue-100 bg-blue-50/80 p-3 text-[#1E3A8A] transition duration-300 group-hover:bg-[#1E3A8A] group-hover:text-white">
                  <Icon size={22} strokeWidth={1.9} />
                </div>
                <h3 className="text-lg font-bold text-slate-900">{title}</h3>
                <p className="mt-3 text-sm leading-6 text-slate-600">{description}</p>
              </article>
            ))}
            <article className="flex flex-col justify-between rounded-2xl bg-gradient-to-br from-[#071638] via-[#102454] to-[#1E3A8A] p-6 text-white shadow-lg shadow-blue-900/15 sm:col-span-2 lg:col-span-1">
              <div>
                <span className="inline-block rounded-lg border border-blue-400/25 bg-blue-500/15 px-3 py-1 text-xs font-semibold tracking-wide text-blue-200">
                  Mulai Sekarang
                </span>
                <h3 className="mt-4 text-lg font-bold">Mulai langkah finansial yang lebih baik</h3>
                <p className="mt-3 text-sm leading-6 text-blue-100/80">Unduh BarFin gratis dan mulai mencatat transaksi pertama Anda hari ini.</p>
              </div>
              <div className="mt-6 flex flex-col gap-3">
                <DownloadLink
                  href={apkUrl}
                  version={version}
                  className="flex items-center justify-center gap-2 rounded-xl bg-blue-500 px-4 py-3 text-sm font-bold text-white shadow-md shadow-blue-950/30 transition hover:bg-blue-400"
                >
                  <span>Unduh APK Sekarang</span>
                  <Download size={15} />
                </DownloadLink>
                <a href="#premium" className="inline-flex items-center justify-center gap-1.5 text-xs font-medium text-blue-200 transition hover:text-white">
                  Bandingkan fitur dengan Paket Premium <ArrowRight size={13} />
                </a>
              </div>
            </article>
          </div>
        </div>
      </section>

      <section id="premium" className="relative overflow-hidden bg-white px-5 py-20 sm:px-8 lg:py-24">
        <div className="absolute right-[-100px] top-20 h-72 w-72 rounded-full bg-blue-100/70 blur-3xl" />
        <div className="relative mx-auto max-w-7xl">
          <div className="mx-auto mb-12 max-w-2xl text-center">
            <span className="text-xs font-extrabold tracking-[0.2em] text-blue-700 uppercase">Pilihan Paket</span>
            <h2 className="mt-4 text-3xl font-extrabold tracking-tight text-[#102454] sm:text-4xl">Mulai gratis, upgrade kapan saja</h2>
            <p className="mt-4 leading-7 text-slate-600">Nikmati pencatatan keuangan harian atau buka semua kemampuan BarFin dengan satu lisensi seumur hidup.</p>
          </div>
          <div className="mx-auto grid max-w-5xl gap-6 lg:grid-cols-2">
            <article className="flex flex-col justify-between rounded-3xl border border-slate-200 bg-white p-7 shadow-sm sm:p-9">
              <div>
                <div className="flex items-center gap-3">
                  <div className="rounded-xl border border-slate-200 bg-slate-50 p-3 text-slate-600"><Receipt size={22} /></div>
                  <div><h3 className="text-xl font-extrabold">Paket Gratis</h3><p className="mt-1 text-sm text-slate-500">Fitur penting untuk mulai mencatat</p></div>
                </div>
                <p className="mt-8 text-4xl font-extrabold tracking-tight text-slate-900">Rp 0<span className="ml-2 text-sm font-medium text-slate-500">selamanya</span></p>
                <ul className="mt-7 space-y-4 text-sm text-slate-600">
                  {['Pencatatan pemasukan dan pengeluaran', 'Kategori transaksi bawaan', 'Ringkasan keuangan dasar', 'Sinkronisasi data dengan akun Anda'].map((item) => (
                    <li key={item} className="flex gap-3"><Check size={18} className="shrink-0 text-emerald-600" />{item}</li>
                  ))}
                </ul>
              </div>
              <div className="mt-9">
                <DownloadLink
                  href={apkUrl}
                  version={version}
                  className="flex w-full items-center justify-center gap-2 rounded-xl bg-slate-900 px-5 py-4 text-sm font-bold text-white shadow-md shadow-slate-950/20 transition hover:-translate-y-0.5 hover:bg-slate-800"
                >
                  <span>Unduh BarFin Gratis (APK)</span>
                  <Download size={16} />
                </DownloadLink>
                <p className="mt-2.5 text-center text-xs text-slate-500">Bebas digunakan selamanya • Tanpa kartu kredit</p>
              </div>
            </article>

            <article className="relative rounded-3xl border border-blue-300 bg-gradient-to-b from-blue-50/80 to-white p-7 shadow-[0_22px_65px_-35px_rgba(37,99,235,0.55)] sm:p-9">
              <div className="absolute right-6 top-0 -translate-y-1/2 rounded-full border border-blue-200 bg-blue-600 px-3.5 py-1 text-[10px] font-bold tracking-wider text-white uppercase shadow-md shadow-blue-600/30">
                PILIHAN TERBAIK
              </div>
              <div className="flex items-center gap-3">
                <div className="rounded-xl bg-[#1E3A8A] p-3 text-white shadow-lg shadow-blue-900/20"><BadgeCheck size={22} /></div>
                <div><h3 className="text-xl font-extrabold text-[#102454]">BarFin Premium</h3><p className="mt-1 text-sm text-slate-500">Lebih leluasa, tanpa batas</p></div>
              </div>
              <div className="mt-7 flex flex-wrap items-baseline gap-x-3 gap-y-1">
                <span className="text-sm font-semibold text-slate-400 line-through">Rp 99.000</span>
                <span className="text-4xl font-extrabold tracking-tight text-[#1E3A8A]">Rp 49.000</span>
                <span className="rounded-full bg-rose-100 px-2.5 py-1 text-[10px] font-extrabold tracking-wide text-rose-700">PROMO PERILISAN</span>
              </div>
              <p className="mt-2 text-sm font-semibold text-slate-600">Sekali bayar, lisensi seumur hidup</p>
              <ul className="mt-6 space-y-3.5 text-sm text-slate-700">
                {[
                  'Semua fitur pencatatan paket Gratis',
                  'Badge Eksklusif Premium di profil kamu',
                  'Ekspor laporan keuangan Excel (.xlsx) tanpa batas',
                  'Kustomisasi kategori transaksi tanpa batasan',
                  'Filter rentang tanggal transaksi bebas (Custom Date Range)',
                  'Catat transaksi Multi-Kategori sekaligus (Split belanja)',
                  'Sinkronisasi cloud database Supabase prioritas tinggi',
                  'Layanan Customer Service VIP langsung via WhatsApp',
                ].map((item) => (
                  <li key={item} className="flex gap-3"><Check size={18} className="shrink-0 text-blue-700" />{item}</li>
                ))}
              </ul>
              <a
                href={WHATSAPP_URL}
                target="_blank"
                rel="noreferrer"
                className="mt-8 flex w-full items-center justify-center gap-2 rounded-xl bg-[#1E3A8A] px-5 py-4 text-sm font-bold text-white shadow-lg shadow-blue-900/20 transition hover:-translate-y-0.5 hover:bg-blue-800"
              >
                Beli Lisensi Premium via WhatsApp <ArrowRight size={17} />
              </a>
              <p className="mt-3 text-center text-xs text-slate-500">Hubungi tim BarFin untuk panduan pembayaran dan aktivasi.</p>
            </article>
          </div>
        </div>
      </section>

      <section id="faq" className="bg-[#F8FAFF] px-5 py-20 sm:px-8 lg:py-24">
        <div className="mx-auto max-w-3xl">
          <div className="mb-10 text-center">
            <span className="text-xs font-extrabold tracking-[0.2em] text-blue-700 uppercase">Ada pertanyaan?</span>
            <h2 className="mt-4 text-3xl font-extrabold tracking-tight text-[#102454] sm:text-4xl">Pertanyaan yang sering diajukan</h2>
          </div>
          <div className="space-y-3">
            {faqs.map(({ question, answer }) => (
              <details key={question} className="group rounded-2xl border border-slate-200 bg-white p-5 shadow-sm open:border-blue-200 open:shadow-md sm:p-6">
                <summary className="flex cursor-pointer list-none items-center justify-between gap-4 text-left text-sm font-bold text-slate-900 sm:text-base">
                  {question}
                  <ChevronDown size={19} className="shrink-0 text-blue-700 transition group-open:rotate-180" />
                </summary>
                <p className="mt-4 max-w-2xl pr-6 text-sm leading-7 text-slate-600">{answer}</p>
              </details>
            ))}
          </div>
        </div>
      </section>

      <section className="bg-[#F8FAFF] px-5 pb-20 sm:px-8 lg:pb-24">
        <div className="mx-auto max-w-7xl rounded-3xl bg-gradient-to-br from-[#102454] via-[#0B1D45] to-[#071638] px-6 py-12 text-center shadow-[0_24px_70px_-32px_rgba(7,22,56,0.7)] sm:px-12 sm:py-16">
          <h2 className="mx-auto max-w-3xl text-3xl font-extrabold tracking-tight text-white sm:text-4xl">
            Mulai Kelola Finansial Anda Lebih Cerdas Hari Ini
          </h2>
          <p className="mx-auto mt-4 max-w-2xl text-sm leading-7 text-blue-100/80 sm:text-base">
            Unduh BarFin gratis sekarang dan nikmati pencatatan keuangan harian yang rapi, aman, dan tanpa ribet.
          </p>
          <div className="mt-8 flex flex-col justify-center gap-3 sm:flex-row">
            <DownloadLink
              href={apkUrl}
              version={version}
              className="inline-flex items-center justify-center gap-2 rounded-xl bg-white px-6 py-3.5 text-sm font-bold text-[#102454] shadow-lg transition hover:-translate-y-0.5 hover:bg-blue-50"
            >
              <span>Unduh BarFin APK</span>
              <Download size={17} aria-hidden="true" />
            </DownloadLink>
            <a
              href={WHATSAPP_URL}
              target="_blank"
              rel="noreferrer"
              className="inline-flex items-center justify-center gap-2 rounded-xl border border-white/25 bg-white/10 px-6 py-3.5 text-sm font-bold text-white transition hover:-translate-y-0.5 hover:bg-white/15"
            >
              <WhatsAppIcon className="h-[17px] w-[17px]" />
              Konsultasi via WhatsApp
            </a>
          </div>
        </div>
      </section>

      <footer className="border-t border-blue-500/15 bg-[#071638] px-5 py-12 text-blue-100/75 sm:px-8">
        <div className="mx-auto flex max-w-7xl flex-col gap-10 md:flex-row md:items-start md:justify-between">
          <div className="max-w-md">
            <a href="#" className="inline-flex items-center gap-3">
              <Image
                src="/logo.png"
                alt="Logo BarFin"
                width={40}
                height={40}
                className="rounded-xl shadow-md shadow-black/20"
              />
              <span className="leading-tight">
                <span className="block text-lg font-extrabold tracking-tight text-white">BarFin</span>
                <span className="block text-[11px] font-medium text-blue-200/70">Catatan Keuangan Cerdas</span>
              </span>
            </a>
            <p className="mt-4 text-xs leading-relaxed text-blue-100/70">
              Aplikasi pencatatan keuangan modern untuk membantu Anda mengelola arus kas harian, multi-kategori belanja, dan evaluasi anggaran finansial secara terstruktur.
            </p>
            <p className="mt-5 text-xs font-semibold text-blue-200">
              © 2026 BarFin by Albar Syahrurrachman. All rights reserved.
            </p>
          </div>

          <div className="flex flex-col gap-8 sm:flex-row sm:gap-12 lg:gap-16">
            <div>
              <p className="text-xs font-bold uppercase tracking-wider text-white">Navigasi Halaman</p>
              <ul className="mt-3.5 space-y-2.5 text-xs">
                <li><a href="#fitur" className="transition hover:text-white">Fitur Unggulan</a></li>
                <li><a href="#keunggulan" className="transition hover:text-white">Keunggulan Aplikasi</a></li>
                <li><a href="#premium" className="transition hover:text-white">Paket &amp; Lisensi</a></li>
                <li><a href="#faq" className="transition hover:text-white">Tanya Jawab (FAQ)</a></li>
              </ul>
            </div>

            <div>
              <p className="text-xs font-bold uppercase tracking-wider text-white">Kontak &amp; Kerjasama</p>
              <ul className="mt-3.5 space-y-3 text-xs">
                <li>
                  <a
                    href={WHATSAPP_URL}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-2.5 text-blue-100/80 transition hover:text-emerald-400"
                    aria-label="Hubungi WhatsApp 081990608817"
                  >
                    <span className="flex h-6 w-6 items-center justify-center rounded-lg bg-emerald-500/10 text-emerald-400">
                      <WhatsAppIcon className="h-3.5 w-3.5 fill-current" />
                    </span>
                    <span>0819-9060-8817</span>
                  </a>
                </li>
                <li>
                  <a
                    href={EMAIL_URL}
                    className="inline-flex items-center gap-2.5 text-blue-100/80 transition hover:text-sky-300"
                    aria-label="Kirim Email ke albars2020@gmail.com"
                  >
                    <span className="flex h-6 w-6 items-center justify-center rounded-lg bg-sky-500/10 text-sky-400">
                      <Mail size={14} />
                    </span>
                    <span>albars2020@gmail.com</span>
                  </a>
                </li>
                <li>
                  <a
                    href={INSTAGRAM_URL}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-2.5 text-blue-100/80 transition hover:text-pink-400"
                    aria-label="Instagram @with.abey"
                  >
                    <span className="flex h-6 w-6 items-center justify-center rounded-lg bg-pink-500/10 text-pink-400">
                      <InstagramIcon className="h-3.5 w-3.5" />
                    </span>
                    <span>@with.abey</span>
                  </a>
                </li>
              </ul>
            </div>

            <div>
              <p className="text-xs font-bold uppercase tracking-wider text-white">Unduh Aplikasi</p>
              <div className="mt-3.5">
                <a
                  href={apkUrl}
                  download="BarFin.apk"
                  className="inline-flex items-center gap-2 rounded-xl bg-blue-600 px-4 py-2.5 text-xs font-bold text-white shadow-md shadow-blue-950/40 transition hover:-translate-y-0.5 hover:bg-blue-500"
                >
                  <Download size={14} />
                  <span>BarFin APK ({version})</span>
                </a>
              </div>
            </div>
          </div>
        </div>
      </footer>
    </main>
  );
}
