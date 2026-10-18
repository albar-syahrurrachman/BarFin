'use client';

import Image from 'next/image';
import { useEffect, useState } from 'react';
import {
  ArrowDown,
  ArrowRight,
  BadgeCheck,
  Bell,
  Check,
  ChevronDown,
  Crown,
  Download,
  FileSpreadsheet,
  LockKeyhole,
  Menu,
  PieChart,
  ReceiptText,
  ShieldCheck,
  ShoppingBasket,
  Smartphone,
  Sparkles,
  Tags,
  X,
} from 'lucide-react';

const FALLBACK_VERSION = 'v7.11.27';
const FALLBACK_APK_URL =
  'https://github.com/AlbarDoang/BarFin/releases/latest/download/BarFin.apk';
const RELEASE_API_URL =
  'https://api.github.com/repos/AlbarDoang/BarFin/releases/latest';
const GITHUB_URL = 'https://github.com/AlbarDoang/BarFin';
const WHATSAPP_URL =
  'https://wa.me/6281990608817?text=Halo%20BarFin%2C%20saya%20ingin%20membeli%20lisensi%20Premium.';

type ReleaseResponse = {
  tag_name?: string;
  assets?: Array<{
    name: string;
    browser_download_url: string;
  }>;
};

const features = [
  {
    icon: ShoppingBasket,
    title: 'Multi-Kategori Split Shopping',
    description:
      'Catat belanjaan dari banyak kategori sekaligus dalam satu struk. Praktis, tanpa perlu membuat transaksi berulang.',
    tone: 'bg-blue-50 text-blue-700',
  },
  {
    icon: ShieldCheck,
    title: 'Privasi 100% Terisolasi',
    description:
      'Data keuangan tersimpan aman dan terisolasi untuk akun Anda. Informasi pribadi tetap menjadi milik Anda.',
    tone: 'bg-emerald-50 text-emerald-700',
  },
  {
    icon: FileSpreadsheet,
    title: 'Ekspor Laporan Excel',
    description:
      'Unduh rekapan transaksi dalam format .xlsx untuk memeriksa anggaran dan merencanakan keuangan bulanan.',
    tone: 'bg-violet-50 text-violet-700',
  },
  {
    icon: Tags,
    title: 'Kategori Sesuai Gaya Anda',
    description:
      'Buat dan kelola kategori transaksi sendiri dengan beragam ikon preset agar pencatatan terasa lebih personal.',
    tone: 'bg-amber-50 text-amber-700',
  },
  {
    icon: Bell,
    title: 'Info & Update Langsung',
    description:
      'Terima pemberitahuan sistem, pembaruan fitur, dan informasi perbaikan bug langsung di dalam aplikasi.',
    tone: 'bg-rose-50 text-rose-700',
  },
];

const faqs = [
  {
    question: 'Bagaimana cara menginstall APK BarFin di HP Android?',
    answer:
      'Unduh APK dari tombol di halaman ini, lalu buka file yang sudah diunduh. Jika diminta, izinkan browser atau pengelola file untuk memasang aplikasi dari sumber ini, kemudian pilih Instal. Pastikan Anda hanya mengunduh APK melalui kanal resmi BarFin.',
  },
  {
    question: 'Apakah data keuangan saya aman?',
    answer:
      'Data tersimpan di layanan cloud Supabase dan diisolasi berdasarkan akun pengguna melalui kebijakan akses database. Data tersimpan dienkripsi dan koneksi menggunakan HTTPS. Jangan pernah membagikan kata sandi atau kode akses akun Anda.',
  },
  {
    question: 'Apakah ada biaya langganan bulanan untuk Premium?',
    answer:
      'Tidak. Lisensi BarFin Premium adalah sekali bayar untuk akses seumur hidup—tanpa tagihan atau biaya langganan bulanan.',
  },
  {
    question: 'Bagaimana jika saya ganti HP?',
    answer:
      'Instal BarFin di perangkat baru dan masuk menggunakan akun yang sama. Data yang tersimpan di cloud akan tersinkronisasi kembali secara otomatis.',
  },
];

function DownloadLink({
  href,
  version,
  className,
}: {
  href: string;
  version: string;
  className: string;
}) {
  return (
    <a
      href={href}
      target="_blank"
      rel="noreferrer"
      className={className}
      aria-label={`Unduh BarFin APK versi ${version}`}
    >
      <Smartphone size={19} aria-hidden="true" />
      Unduh BarFin APK ({version})
      <Download size={17} aria-hidden="true" />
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
      } catch (error) {
        if (error instanceof Error && error.name === 'AbortError') return;
        console.warn('Gagal memuat rilis terbaru BarFin; memakai versi fallback.', error);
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
            <div className="mb-7 inline-flex items-center gap-2 rounded-full border border-blue-300/20 bg-white/5 px-4 py-2 text-xs font-semibold tracking-wide text-blue-100 shadow-inner backdrop-blur">
              <Sparkles size={15} className="text-amber-300" />
              FINANSIAL LEBIH TENANG, SETIAP HARI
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
            <div className="mt-8 flex flex-wrap gap-x-6 gap-y-3 text-xs font-medium text-blue-100/75">
              <span className="inline-flex items-center gap-2"><Check size={15} className="text-emerald-300" /> Praktis untuk keseharian</span>
              <span className="inline-flex items-center gap-2"><Check size={15} className="text-emerald-300" /> Data tersinkronisasi</span>
              <span className="inline-flex items-center gap-2"><Check size={15} className="text-emerald-300" /> Tanpa biaya bulanan</span>
            </div>
          </div>

          <div className="relative mx-auto flex min-h-[475px] w-full max-w-[520px] items-center justify-center">
            <div className="absolute h-[360px] w-[360px] rounded-full bg-blue-500/20 blur-3xl" />
            <div className="absolute right-4 top-10 h-24 w-24 rounded-full border border-blue-200/10" />
            <div className="absolute bottom-6 left-6 h-14 w-14 rounded-full border border-blue-200/10" />
            <div className="relative z-10 w-[270px] rounded-[2.65rem] border-[7px] border-slate-800 bg-slate-950 p-2 shadow-2xl shadow-blue-950/60 ring-1 ring-white/20 transition duration-500 hover:-translate-y-2">
              <div className="overflow-hidden rounded-[2rem] bg-[#F6F8FC] text-slate-900">
                <div className="flex h-8 items-center justify-center bg-white">
                  <div className="h-1.5 w-16 rounded-full bg-slate-200" />
                </div>
                <div className="bg-gradient-to-br from-[#1E3A8A] to-[#2563EB] px-5 pb-5 pt-3 text-white">
                  <div className="flex items-center justify-between">
                    <div>
                      <p className="text-[10px] text-blue-100">Selamat pagi,</p>
                      <p className="text-sm font-bold">Rani 👋</p>
                    </div>
                    <div className="rounded-full border border-white/20 bg-white/15 p-2">
                      <Bell size={14} />
                    </div>
                  </div>
                  <div className="mt-5 rounded-2xl border border-white/15 bg-white/10 p-4 backdrop-blur">
                    <p className="text-[10px] font-medium text-blue-100">Total Saldo</p>
                    <p className="mt-1 text-[23px] font-extrabold tracking-tight">Rp 8.450.000</p>
                    <div className="mt-3 flex items-center gap-1.5 text-[10px] text-blue-100">
                      <PieChart size={12} /> Keuangan bulan ini
                    </div>
                  </div>
                </div>
                <div className="space-y-4 px-4 py-4">
                  <div className="grid grid-cols-2 gap-2">
                    <div className="rounded-xl bg-white p-3 shadow-sm">
                      <div className="mb-2 inline-flex rounded-lg bg-rose-50 p-1.5 text-rose-500"><ArrowDown size={13} /></div>
                      <p className="text-[9px] text-slate-500">Pengeluaran</p>
                      <p className="mt-0.5 text-xs font-bold">Rp 2.150.000</p>
                    </div>
                    <div className="rounded-xl bg-white p-3 shadow-sm">
                      <div className="mb-2 inline-flex rounded-lg bg-emerald-50 p-1.5 text-emerald-600"><ArrowRight size={13} /></div>
                      <p className="text-[9px] text-slate-500">Pemasukan</p>
                      <p className="mt-0.5 text-xs font-bold">Rp 5.000.000</p>
                    </div>
                  </div>
                  <div className="rounded-xl bg-white p-3 shadow-sm">
                    <div className="mb-3 flex items-center justify-between">
                      <p className="text-[11px] font-bold">Transaksi terbaru</p>
                      <span className="text-[9px] font-semibold text-blue-600">Lihat semua</span>
                    </div>
                    {[
                      ['🛒', 'Belanja bulanan', 'Hari ini, 10:42', '- Rp 425.000', 'text-rose-600'],
                      ['☕', 'Kopi & camilan', 'Hari ini, 08:15', '- Rp 38.000', 'text-rose-600'],
                      ['💼', 'Gaji bulanan', 'Kemarin', '+ Rp 5.000.000', 'text-emerald-600'],
                    ].map(([icon, title, detail, amount, color]) => (
                      <div key={title} className="flex items-center gap-2.5 border-t border-slate-100 py-2.5 first:border-0">
                        <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-slate-50 text-sm">{icon}</span>
                        <div className="min-w-0 flex-1">
                          <p className="truncate text-[10px] font-semibold">{title}</p>
                          <p className="text-[9px] text-slate-400">{detail}</p>
                        </div>
                        <span className={`whitespace-nowrap text-[9px] font-bold ${color}`}>{amount}</span>
                      </div>
                    ))}
                  </div>
                  <div className="flex justify-around border-t border-slate-100 pt-3 text-[9px] font-medium text-slate-400">
                    <span className="text-blue-700">⌂ Beranda</span><span>▤ Transaksi</span><span>◷ Laporan</span><span>☻ Profil</span>
                  </div>
                </div>
              </div>
            </div>
            <div className="absolute left-0 top-[105px] z-20 flex animate-[barfin-float_5s_ease-in-out_infinite] items-center gap-2 rounded-2xl border border-white/60 bg-white/95 px-4 py-3 text-xs font-bold text-slate-800 shadow-xl shadow-blue-950/15 backdrop-blur transition hover:shadow-2xl motion-reduce:animate-none sm:left-[-18px]">
              <span className="text-base">✨</span> Mode Multi-Kategori
            </div>
            <div className="absolute bottom-[80px] right-0 z-20 flex animate-[barfin-float_6s_ease-in-out_infinite] items-center gap-2 rounded-2xl border border-white/60 bg-white/95 px-4 py-3 text-xs font-bold text-slate-800 shadow-xl shadow-blue-950/15 backdrop-blur transition hover:shadow-2xl motion-reduce:animate-none sm:right-[-18px]">
              <span className="text-base">👑</span> Member Premium Aktif
            </div>
          </div>
        </div>
        <div className="absolute bottom-0 left-0 h-px w-full bg-gradient-to-r from-transparent via-blue-300/30 to-transparent" />
      </section>

      <section id="keunggulan" className="border-b border-slate-100 bg-white">
        <div className="mx-auto grid max-w-7xl gap-5 px-5 py-8 sm:grid-cols-3 sm:px-8 lg:py-10">
          {[
            [LockKeyhole, 'Privasi yang dijaga', 'Akses data khusus untuk akun Anda'],
            [ReceiptText, 'Catatan lebih teratur', 'Pemasukan dan pengeluaran dalam satu tempat'],
            [BadgeCheck, 'Premium sekali bayar', 'Nikmati fitur tanpa biaya bulanan'],
          ].map(([Icon, title, description]) => (
            <div key={title as string} className="flex items-center gap-4 rounded-2xl px-4 py-3">
              <span className="rounded-xl bg-blue-50 p-3 text-blue-700">
                <Icon size={21} />
              </span>
              <span>
                <span className="block text-sm font-bold text-slate-800">{title as string}</span>
                <span className="mt-1 block text-xs text-slate-500">{description as string}</span>
              </span>
            </div>
          ))}
        </div>
      </section>

      <section id="fitur" className="bg-[#F8FAFF] px-5 py-20 sm:px-8 lg:py-24">
        <div className="mx-auto max-w-7xl">
          <div className="mx-auto mb-12 max-w-2xl text-center">
            <span className="text-xs font-extrabold tracking-[0.2em] text-blue-700 uppercase">Semua yang Anda butuhkan</span>
            <h2 className="mt-4 text-3xl font-extrabold tracking-tight text-[#102454] sm:text-4xl">
              Keuangan lebih teratur, hidup lebih ringan
            </h2>
            <p className="mt-4 leading-7 text-slate-600">
              Fitur yang dirancang untuk membantu Anda mengelola transaksi dengan mudah dan mengambil keputusan finansial yang lebih baik.
            </p>
          </div>
          <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
            {features.map(({ icon: Icon, title, description, tone }) => (
              <article key={title} className="group rounded-2xl border border-slate-200/80 bg-white p-6 shadow-[0_8px_30px_-20px_rgba(15,23,42,0.25)] transition duration-300 hover:-translate-y-1 hover:border-blue-200 hover:shadow-xl hover:shadow-blue-900/5">
                <div className={`mb-5 inline-flex rounded-2xl p-3 ${tone} transition group-hover:scale-105`}>
                  <Icon size={23} strokeWidth={2.1} />
                </div>
                <h3 className="text-lg font-bold text-slate-900">{title}</h3>
                <p className="mt-3 text-sm leading-6 text-slate-600">{description}</p>
              </article>
            ))}
            <article className="flex flex-col justify-between rounded-2xl bg-gradient-to-br from-[#1E3A8A] to-[#2563EB] p-6 text-white shadow-lg shadow-blue-900/15 sm:col-span-2 lg:col-span-1">
              <div>
                <div className="mb-5 inline-flex rounded-2xl bg-white/15 p-3"><Sparkles size={23} /></div>
                <h3 className="text-lg font-bold">Mulai langkah finansial yang lebih baik</h3>
                <p className="mt-3 text-sm leading-6 text-blue-100">Unduh BarFin gratis dan mulai mencatat transaksi pertama Anda hari ini.</p>
              </div>
              <a href="#premium" className="mt-6 inline-flex items-center gap-2 text-sm font-bold hover:gap-3">
                Kenali paket BarFin <ArrowRight size={16} />
              </a>
            </article>
          </div>
        </div>
      </section>

      <section id="premium" className="relative overflow-hidden bg-white px-5 py-20 sm:px-8 lg:py-24">
        <div className="absolute right-[-100px] top-20 h-72 w-72 rounded-full bg-blue-100/70 blur-3xl" />
        <div className="relative mx-auto max-w-7xl">
          <div className="mx-auto mb-12 max-w-2xl text-center">
            <span className="text-xs font-extrabold tracking-[0.2em] text-blue-700 uppercase">Pilih yang sesuai untuk Anda</span>
            <h2 className="mt-4 text-3xl font-extrabold tracking-tight text-[#102454] sm:text-4xl">Mulai gratis, upgrade kapan saja</h2>
            <p className="mt-4 leading-7 text-slate-600">Nikmati pencatatan keuangan harian atau buka semua kemampuan BarFin dengan satu lisensi seumur hidup.</p>
          </div>
          <div className="mx-auto grid max-w-5xl gap-6 lg:grid-cols-2">
            <article className="rounded-3xl border border-slate-200 bg-white p-7 shadow-sm sm:p-9">
              <div className="flex items-center gap-3">
                <div className="rounded-xl bg-slate-100 p-3 text-slate-600"><ReceiptText size={22} /></div>
                <div><h3 className="text-xl font-extrabold">Paket Gratis</h3><p className="mt-1 text-sm text-slate-500">Fitur penting untuk mulai mencatat</p></div>
              </div>
              <p className="mt-8 text-4xl font-extrabold tracking-tight text-slate-900">Rp 0<span className="ml-2 text-sm font-medium text-slate-500">selamanya</span></p>
              <ul className="mt-7 space-y-4 text-sm text-slate-600">
                {['Pencatatan pemasukan dan pengeluaran', 'Kategori transaksi bawaan', 'Ringkasan keuangan dasar', 'Sinkronisasi data dengan akun Anda'].map((item) => (
                  <li key={item} className="flex gap-3"><Check size={18} className="shrink-0 text-emerald-600" />{item}</li>
                ))}
              </ul>
              <a href="#fitur" className="mt-9 flex w-full items-center justify-center rounded-xl border border-slate-300 px-5 py-3.5 text-sm font-bold text-slate-700 transition hover:bg-slate-50">
                Mulai dengan Gratis
              </a>
            </article>

            <article className="relative rounded-3xl border border-blue-300 bg-gradient-to-b from-blue-50/80 to-white p-7 shadow-[0_22px_65px_-35px_rgba(37,99,235,0.55)] sm:p-9">
              <div className="absolute right-6 top-0 -translate-y-1/2 rounded-full bg-amber-400 px-4 py-2 text-[11px] font-extrabold tracking-wide text-amber-950 shadow-md">
                👑 REKOMENDASI
              </div>
              <div className="flex items-center gap-3">
                <div className="rounded-xl bg-blue-700 p-3 text-white shadow-lg shadow-blue-700/20"><Crown size={22} /></div>
                <div><h3 className="text-xl font-extrabold text-[#102454]">BarFin Premium</h3><p className="mt-1 text-sm text-slate-500">Lebih leluasa, tanpa batas</p></div>
              </div>
              <div className="mt-7 flex flex-wrap items-baseline gap-x-3 gap-y-1">
                <span className="text-sm font-semibold text-slate-400 line-through">Rp 99.000</span>
                <span className="text-4xl font-extrabold tracking-tight text-[#1E3A8A]">Rp 49.000</span>
                <span className="rounded-full bg-rose-100 px-2.5 py-1 text-[10px] font-extrabold tracking-wide text-rose-700">PROMO PERILISAN</span>
              </div>
              <p className="mt-2 text-sm font-semibold text-slate-600">Sekali bayar, lisensi seumur hidup</p>
              <ul className="mt-6 space-y-3.5 text-sm text-slate-700">
                {['Semua fitur pencatatan paket Gratis', 'Transaksi multi-kategori dalam satu struk', 'Kustomisasi kategori tanpa batas', 'Filter transaksi dengan rentang tanggal bebas', 'Ekspor laporan Excel tanpa batas'].map((item) => (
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

      <section className="bg-[#102454] px-5 py-16 text-white sm:px-8">
        <div className="mx-auto flex max-w-7xl flex-col items-center justify-between gap-7 text-center sm:flex-row sm:text-left">
          <div>
            <h2 className="text-2xl font-extrabold sm:text-3xl">Siap mengatur keuangan lebih cerdas?</h2>
            <p className="mt-2 text-sm text-blue-100">Mulai kebiasaan finansial yang lebih baik bersama BarFin.</p>
          </div>
          <DownloadLink
            href={apkUrl}
            version={version}
            className="inline-flex items-center justify-center gap-2 rounded-xl bg-white px-5 py-3.5 text-sm font-extrabold text-[#1E3A8A] shadow-lg transition hover:-translate-y-0.5 hover:bg-blue-50"
          />
        </div>
      </section>

      <footer className="bg-[#071638] px-5 py-10 text-blue-100/75 sm:px-8">
        <div className="mx-auto flex max-w-7xl flex-col gap-8 sm:flex-row sm:items-end sm:justify-between">
          <div>
            <a href="#" className="inline-flex items-center gap-3">
              <Image src="/logo.png" alt="" width={38} height={38} className="rounded-lg" />
              <span className="text-lg font-extrabold text-white">BarFin</span>
            </a>
            <p className="mt-3 max-w-md text-xs leading-6">
              © BarFin 2026. Dibuat dengan cinta untuk pengelolaan finansial yang lebih baik.
            </p>
          </div>
          <div className="flex flex-wrap gap-x-6 gap-y-3 text-xs font-semibold">
            <a href={GITHUB_URL} target="_blank" rel="noreferrer" className="transition hover:text-white">GitHub Repository</a>
            <a href="https://wa.me/6281990608817" target="_blank" rel="noreferrer" className="transition hover:text-white">WhatsApp Dukungan</a>
            <a href="/admin" className="text-blue-200/60 transition hover:text-white">Login Admin</a>
          </div>
        </div>
      </footer>
    </main>
  );
}
