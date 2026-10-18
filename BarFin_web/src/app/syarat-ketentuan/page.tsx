import type { Metadata } from 'next';
import Link from 'next/link';
import {
  ArrowLeft,
  BadgeCheck,
  BriefcaseBusiness,
  CircleUserRound,
  RefreshCw,
} from 'lucide-react';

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
      <header className="border-b border-blue-100 bg-white">
        <div className="mx-auto max-w-5xl px-5 py-5 sm:px-8">
          <Link
            href="/"
            className="inline-flex items-center gap-2 rounded-full border border-slate-200 px-4 py-2 text-sm font-semibold text-[#102454] transition hover:border-blue-300 hover:bg-blue-50"
          >
            <ArrowLeft size={16} aria-hidden="true" />
            Kembali ke Beranda
          </Link>
        </div>
      </header>

      <div className="mx-auto w-full max-w-5xl flex-1 px-5 py-12 sm:px-8 sm:py-16">
        <div className="mb-9 max-w-3xl">
          <p className="text-xs font-extrabold tracking-[0.2em] text-blue-700 uppercase">
            Informasi &amp; Legal
          </p>
          <h1 className="mt-3 text-3xl font-extrabold tracking-tight text-[#102454] sm:text-4xl">
            Syarat &amp; Ketentuan BarFin
          </h1>
          <p className="mt-4 text-sm leading-7 text-slate-600 sm:text-base">
            Ketentuan penggunaan lisensi dan layanan BarFin yang perlu dipahami
            oleh setiap pengguna.
          </p>
        </div>

        <div className="space-y-4">
          {terms.map(({ icon: Icon, title, description }, index) => (
            <section
              key={title}
              className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm sm:p-7"
            >
              <div className="flex items-start gap-4">
                <div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-blue-50 text-blue-700">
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

      <footer className="border-t border-blue-500/15 bg-[#071638] px-5 py-7 text-center text-xs text-blue-100/75 sm:px-8">
        © 2026 BarFin by Albar Syahrurrachman. All rights reserved.
      </footer>
    </main>
  );
}
