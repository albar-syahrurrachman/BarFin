import Image from 'next/image';
import Link from 'next/link';
import versionConfig from '@/config/version.json';
import { Download, Mail } from 'lucide-react';

const APK_URL =
  'https://ywmodspxtqpgdevdyzfm.supabase.co/storage/v1/object/public/releases/BarFin.apk';
const WHATSAPP_URL =
  'https://wa.me/6281990608817?text=Halo%20BarFin%2C%20saya%20ingin%20bertanya%20seputar%20aplikasi%20atau%20kerjasama.';
const EMAIL_URL =
  'mailto:albars2020@gmail.com?subject=Pertanyaan%20/%20Kerjasama%20BarFin';
const INSTAGRAM_URL =
  'https://www.instagram.com/with.abey?srtk=MWg5ZnEyM2l1NWI5dQ==';
const version = versionConfig.version;

function WhatsAppIcon({ className = 'h-4 w-4' }: { className?: string }) {
  return (
    <svg
      className={className}
      viewBox="0 0 24 24"
      fill="currentColor"
      aria-hidden="true"
    >
      <path d="M.057 24l1.687-6.163c-1.041-1.804-1.588-3.849-1.587-5.946.003-6.556 5.338-11.891 11.893-11.891 3.181.001 6.167 1.24 8.413 3.488 2.245 2.248 3.481 5.236 3.48 8.414-.003 6.557-5.338 11.892-11.893 11.892-1.99-.001-3.951-.5-5.688-1.448l-6.305 1.654zm6.597-3.807c1.676.995 3.276 1.591 5.392 1.592 5.448 0 9.886-4.434 9.889-9.885.002-5.462-4.415-9.89-9.881-9.892-5.452 0-9.887 4.434-9.889 9.884-.001 2.225.651 3.891 1.746 5.634l-.999 3.648 3.742-.981zm11.387-5.464c-.074-.124-.272-.198-.57-.347-.297-.149-1.758-.868-2.031-.967-.272-.099-.47-.149-.669.149-.198.297-.768.967-.941 1.165-.173.198-.347.223-.644.074-.297-.149-1.255-.462-2.39-1.475-.883-.788-1.48-1.761-1.653-2.059-.173-.297-.018-.458.13-.606.134-.133.297-.347.446-.521.151-.172.2-.296.3-.495.099-.198.05-.372-.025-.521-.075-.148-.669-1.611-.916-2.206-.242-.579-.487-.501-.669-.51l-.57-.01c-.198 0-.52.074-.792.372s-1.04 1.016-1.04 2.479 1.065 2.876 1.213 3.074c.149.198 2.095 3.2 5.076 4.487.709.306 1.263.489 1.694.626.712.226 1.36.194 1.872.118.571-.085 1.758-.719 2.006-1.413.248-.695.248-1.29.173-1.414z" />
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

export default function LegalFooter() {
  return (
    <footer className="border-t border-blue-500/15 bg-[#071638] px-5 py-12 text-blue-100/75 sm:px-8">
      <div className="mx-auto flex max-w-7xl flex-col gap-10 md:flex-row md:items-start md:justify-between">
        <div className="max-w-md">
          <Link href="/" className="inline-flex items-center gap-3">
            <Image
              src="/logo.png"
              alt="Logo BarFin"
              width={40}
              height={40}
              className="rounded-xl shadow-md shadow-black/20"
            />
            <span className="leading-tight">
              <span className="block text-lg font-extrabold tracking-tight text-white">
                BarFin
              </span>
              <span className="block text-[11px] font-medium text-blue-200/70">
                Catatan Keuangan Cerdas
              </span>
            </span>
          </Link>
          <p className="mt-4 text-xs leading-relaxed text-blue-100/70">
            Aplikasi pencatatan keuangan modern untuk membantu Anda mengelola arus kas harian, multi-kategori belanja, dan evaluasi anggaran finansial secara terstruktur.
          </p>
          <p className="mt-5 text-xs font-semibold text-blue-200">
            © 2026 BarFin by Albar Syahrurrachman. All rights reserved.
          </p>
        </div>

        <div className="flex flex-col gap-6 sm:flex-row sm:gap-8 lg:gap-10">
          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-white">
              Navigasi Halaman
            </p>
            <ul className="mt-3.5 space-y-2.5 text-xs">
              <li>
                <Link href="/#fitur" className="transition hover:text-white">
                  Fitur Unggulan
                </Link>
              </li>
              <li>
                <Link href="/#keunggulan" className="transition hover:text-white">
                  Keunggulan Aplikasi
                </Link>
              </li>
              <li>
                <Link href="/#premium" className="transition hover:text-white">
                  Paket &amp; Lisensi
                </Link>
              </li>
              <li>
                <Link href="/#faq" className="transition hover:text-white">
                  Tanya Jawab (FAQ)
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-white">
              Informasi &amp; Legal
            </p>
            <ul className="mt-3.5 space-y-2.5 text-xs">
              <li>
                <Link href="/privasi" className="transition hover:text-white">
                  Kebijakan Privasi
                </Link>
              </li>
              <li>
                <Link
                  href="/syarat-ketentuan"
                  className="transition hover:text-white"
                >
                  Syarat &amp; Ketentuan
                </Link>
              </li>
            </ul>
          </div>

          <div>
            <p className="text-xs font-bold uppercase tracking-wider text-white">
              Kontak &amp; Kerjasama
            </p>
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
            <p className="text-xs font-bold uppercase tracking-wider text-white">
              Unduh Aplikasi
            </p>
            <div className="mt-3.5">
              <a
                href={APK_URL}
                download="BarFin.apk"
                className="inline-flex items-center gap-2 whitespace-nowrap rounded-xl bg-blue-600 px-3 py-2.5 text-xs font-bold text-white shadow-md shadow-blue-950/40 transition hover:-translate-y-0.5 hover:bg-blue-500"
              >
                <Download size={14} />
                <span>BarFin APK ({version})</span>
              </a>
            </div>
          </div>
        </div>
      </div>
    </footer>
  );
}
