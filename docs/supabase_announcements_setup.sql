-- =========================================================================
-- BarFin - Skrip Setup Tabel Pengumuman & Push Notifikasi Sistem
-- Jalankan skrip ini di Supabase SQL Editor (Dashboard > SQL Editor > Run)
-- =========================================================================

-- 1. Buat Tabel `app_announcements` jika belum ada
CREATE TABLE IF NOT EXISTS public.app_announcements (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title TEXT NOT NULL,
    message TEXT NOT NULL,
    type TEXT NOT NULL DEFAULT 'info' CHECK (type IN ('update', 'maintenance', 'bugfix', 'info')),
    action_url TEXT,
    action_label TEXT DEFAULT 'Buka Tautan',
    target_version TEXT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- 2. Aktifkan Row Level Security (RLS)
ALTER TABLE public.app_announcements ENABLE ROW LEVEL SECURITY;

-- 3. Hapus Policy Lama (jika pernah dibuat sebelumnya) untuk mencegah duplikasi
DROP POLICY IF EXISTS "Allow public and user read active announcements" ON public.app_announcements;
DROP POLICY IF EXISTS "Allow admin full access to announcements" ON public.app_announcements;

-- 4. Policy Baca (SELECT):
-- Pengguna mobile dan pengunjung dapat membaca pengumuman yang aktif (is_active = true).
-- Admin (albars2020@gmail.com) dapat membaca seluruh pengumuman (aktif maupun nonaktif).
CREATE POLICY "Allow public and user read active announcements" 
ON public.app_announcements
FOR SELECT 
USING (
    is_active = true 
    OR (auth.jwt() ->> 'email') = 'albars2020@gmail.com'
);

-- 5. Policy Tulis/Ubah/Hapus (ALL: INSERT, UPDATE, DELETE):
-- HANYA email administrator BarFin ('albars2020@gmail.com') yang diizinkan mengelola pengumuman.
CREATE POLICY "Allow admin full access to announcements" 
ON public.app_announcements
FOR ALL 
TO authenticated 
USING (
    (auth.jwt() ->> 'email') = 'albars2020@gmail.com'
)
WITH CHECK (
    (auth.jwt() ->> 'email') = 'albars2020@gmail.com'
);

-- 6. Tambahkan ke Supabase Realtime (Opsional & Aman)
-- Memungkinkan aplikasi mobile menerima siaran notifikasi secara instan saat aplikasi terbuka
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_publication_tables 
        WHERE pubname = 'supabase_realtime' 
        AND schemaname = 'public' 
        AND tablename = 'app_announcements'
    ) THEN
        ALTER PUBLICATION supabase_realtime ADD TABLE public.app_announcements;
    END IF;
END $$;

-- 7. Buat Index untuk performa query cepat berdasarkan status aktif dan tanggal
CREATE INDEX IF NOT EXISTS idx_announcements_active_created 
ON public.app_announcements (is_active, created_at DESC);

-- =========================================================================
-- Selesai! Tabel `app_announcements` siap digunakan untuk Web & Mobile.
-- =========================================================================
