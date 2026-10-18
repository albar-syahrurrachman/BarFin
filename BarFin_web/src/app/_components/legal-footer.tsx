import Image from 'next/image';
import Link from 'next/link';
import { Download, Mail, MessageCircle } from 'lucide-react';

const APK_URL =
  'https://ywmodspxtqpgdevdyzfm.supabase.co/storage/v1/object/public/releases/BarFin.apk';
const WHATSAPP_URL = 'https://wa.me/6281990608817';
const EMAIL_URL = 'mailto:albars2020@gmail.com';

export default function LegalFooter() {
  return (
    <footer className="border-t border-blue-500/15 bg-[#071638] px-5 py-10 text-blue-100/75 sm:px-8">
      <div className="mx-auto grid max-w-7xl gap-9 sm:grid-cols-2 lg:grid-cols-[1.5fr_1fr_1fr_1fr] lg:gap-12">
        <div>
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
          <p className="mt-4 max-w-sm text-xs leading-relaxed text-blue-100/70">
            Aplikasi pencatatan keuangan modern untuk membantu Anda mengelola
            arus kas harian dan evaluasi anggaran finansial secara terstruktur.
          </p>
        </div>

        <div>
          <h2 className="text-xs font-bold uppercase tracking-wider text-white">
            Navigasi
          </h2>
          <ul className="mt-3.5 space-y-2.5 text-xs">
            <li>
              <Link href="/#fitur" className="transition hover:text-white">
                Fitur Unggulan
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
          <h2 className="text-xs font-bold uppercase tracking-wider text-white">
            Informasi &amp; Legal
          </h2>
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
          <h2 className="text-xs font-bold uppercase tracking-wider text-white">
            Kontak &amp; Unduh
          </h2>
          <ul className="mt-3.5 space-y-3 text-xs">
            <li>
              <a
                href={WHATSAPP_URL}
                target="_blank"
                rel="noreferrer"
                className="inline-flex items-center gap-2.5 transition hover:text-emerald-400"
              >
                <MessageCircle size={15} className="text-emerald-400" />
                0819-9060-8817
              </a>
            </li>
            <li>
              <a
                href={EMAIL_URL}
                className="inline-flex items-center gap-2.5 transition hover:text-sky-300"
              >
                <Mail size={15} className="text-sky-400" />
                albars2020@gmail.com
              </a>
            </li>
            <li>
              <a
                href={APK_URL}
                download="BarFin.apk"
                className="inline-flex items-center gap-2 rounded-lg bg-blue-600 px-3 py-2 font-bold text-white transition hover:bg-blue-500"
              >
                <Download size={14} aria-hidden="true" />
                Unduh BarFin APK
              </a>
            </li>
          </ul>
        </div>
      </div>

      <p className="mx-auto mt-9 max-w-7xl border-t border-white/10 pt-5 text-center text-xs text-blue-100/60">
        © 2026 BarFin by Albar Syahrurrachman. All rights reserved.
      </p>
    </footer>
  );
}
