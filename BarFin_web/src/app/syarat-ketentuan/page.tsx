import type { Metadata } from 'next';
import Link from 'next/link';
import {
  ArrowLeft,
  BadgeCheck,
  BriefcaseBusiness,
  CircleUserRound,
  RefreshCw,
} from 'lucide-react';
import LegalFooter from '../_components/legal-footer';

export const metadata: Metadata = {
  title: 'Syarat & Ketentuan | BarFin',
  description:
    'Syarat penggunaan, lisensi, tanggung jawab akun, dan ketentuan layanan BarFin.',
};

const terms = [
  {
    icon: BadgeCheck,
    title: 'Hak Cipta & Kepemilikan Intelektual',
    description:
      'Hak cipta penuh atas aplikasi BarFin, mencakup nama merek, kode sumber, struktur basis data, aset grafis, dan desain antarmuka adalah milik sah Albar Syahrurrachman.',
  },
  {
    icon: BriefcaseBusiness,
    title: 'Ketentuan Lisensi Komersial',
    description:
      'Aplikasi ini dilisensikan kepada pengguna untuk keperluan pengelolaan keuangan pribadi atau usaha. Dilarang keras merekayasa balik (reverse-engineering), membajak, menggandakan, mendistribusikan ulang, atau menjual kembali (reselling) tanpa izin tertulis dari pemilik hak cipta.',
  },
  {
    icon: CircleUserRound,
    title: 'Tanggung Jawab Akun',
    description:
      'Pengguna bertanggung jawab menjaga keamanan kredensial akun dan perangkat masing-masing.',
  },
  {
    icon: RefreshCw,
    title: 'Ketentuan Layanan',
    description:
      'Pengembang berkomitmen menjaga keandalan dan ketersediaan aplikasi dengan pembaruan sistem berkala.',
  },
];

export default function TermsPage() {
  return (
    <main className="flex min-h-screen flex-1 flex-col bg-[#F8FAFF] text-slate-900">
      <header className="relative overflow-hidden bg-[#071638] text-white">
        <div className="absolute inset-0 bg-gradient-to-br from-blue-700/40 via-transparent to-indigo-400/10" />
        <div className="relative mx-auto max-w-7xl px-5 pb-12 pt-6 sm:px-8 sm:pb-16">
          <Link
            href="/"
            className="inline-flex items-center gap-2 rounded-full border border-white/20 bg-white/5 px-4 py-2 text-sm font-semibold text-white transition hover:bg-white/10"
          >
            <ArrowLeft size={16} aria-hidden="true" />
            Kembali ke Beranda
          </Link>
          <div className="mt-12 flex items-center justify-between gap-8 sm:mt-16">
            <div className="max-w-3xl">
              <p className="text-xs font-extrabold tracking-[0.2em] text-blue-300 uppercase">
                Informasi &amp; Legal
              </p>
              <h1 className="mt-3 text-3xl font-extrabold tracking-tight sm:text-5xl">
                Syarat &amp; Ketentuan BarFin
              </h1>
              <p className="mt-4 max-w-2xl text-sm leading-7 text-blue-100/80 sm:text-base">
                Ketentuan penggunaan lisensi dan layanan BarFin yang perlu
                dipahami oleh setiap pengguna.
              </p>
            </div>
            <div className="relative flex h-16 w-16 shrink-0 items-center justify-center sm:h-32 sm:w-32">
              <div className="absolute inset-0 rounded-full bg-indigo-500/25 blur-2xl animate-pulse" />
              <div className="relative flex h-12 w-12 animate-bounce items-center justify-center rounded-2xl border border-blue-200/25 bg-gradient-to-br from-blue-400/30 to-indigo-300/10 text-blue-100 shadow-[0_0_45px_rgba(59,130,246,0.3)] [animation-duration:3s] sm:h-24 sm:w-24 sm:rounded-3xl">
                <BadgeCheck
                  size={48}
                  className="h-7 w-7 sm:h-12 sm:w-12"
                  strokeWidth={1.5}
                  aria-hidden="true"
                />
              </div>
            </div>
          </div>
        </div>
      </header>

      <div className="mx-auto w-full max-w-7xl flex-1 px-5 py-10 sm:px-8 sm:py-14">
        <div className="grid gap-4 md:grid-cols-2">
          {terms.map(({ icon: Icon, title, description }, index) => (
            <section
              key={title}
              className="group rounded-2xl border border-blue-100/80 bg-white p-5 shadow-[0_10px_35px_-25px_rgba(16,36,84,0.35)] transition duration-300 hover:-translate-y-1 hover:border-blue-200 hover:shadow-[0_20px_45px_-25px_rgba(30,64,175,0.35)] sm:p-7"
            >
              <div className="flex items-start gap-4">
                <div className="flex h-12 w-12 shrink-0 items-center justify-center rounded-xl bg-gradient-to-br from-blue-50 to-indigo-50 text-blue-700 ring-1 ring-blue-100 transition group-hover:from-blue-100 group-hover:to-indigo-100">
                  <Icon size={21} aria-hidden="true" />
                </div>
                <div>
                  <p className="text-xs font-bold tracking-wider text-blue-700 uppercase">
                    Ketentuan {String(index + 1).padStart(2, '0')}
                  </p>
                  <h2 className="mt-1 text-lg font-bold text-[#102454]">
                    {title}
                  </h2>
                  <p className="mt-2 text-sm leading-7 text-slate-600">
                    {description}
                  </p>
                </div>
              </div>
            </section>
          ))}
        </div>
      </div>

      <LegalFooter />
    </main>
  );
}
