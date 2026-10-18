-- =========================================================================
-- BarFin - Skrip Pembaruan Database (Kategori Kustom & Lampiran Bukti Struk)
-- Jalankan skrip ini di Supabase SQL Editor (Dashboard > SQL Editor > Run)
-- =========================================================================

-- 1. Dukungan Kategori Kustom Pengguna pada Tabel `categories`
-- Menambahkan kolom `user_id` untuk membedakan kategori bawaan (NULL) vs buatan user
ALTER TABLE public.categories 
ADD COLUMN IF NOT EXISTS user_id uuid REFERENCES auth.users(id) ON DELETE CASCADE;

-- Aktifkan Row Level Security (RLS) pada tabel categories
ALTER TABLE public.categories ENABLE ROW LEVEL SECURITY;

-- Policy: Semua pengguna bisa membaca kategori default (user_id IS NULL) dan kategori milik mereka sendiri
DROP POLICY IF EXISTS "Allow select default and own categories" ON public.categories;
CREATE POLICY "Allow select default and own categories" ON public.categories
  FOR SELECT USING (user_id IS NULL OR user_id = auth.uid());

-- Policy: Pengguna terautentikasi dapat membuat kategori baru milik mereka sendiri
DROP POLICY IF EXISTS "Allow insert own custom categories" ON public.categories;
CREATE POLICY "Allow insert own custom categories" ON public.categories
  FOR INSERT WITH CHECK (auth.uid() IS NOT NULL AND user_id = auth.uid());

-- Policy: Pengguna dapat mengubah atau menghapus kategori buatan mereka sendiri
DROP POLICY IF EXISTS "Allow update own custom categories" ON public.categories;
CREATE POLICY "Allow update own custom categories" ON public.categories
  FOR UPDATE USING (auth.uid() = user_id) WITH CHECK (auth.uid() = user_id);

DROP POLICY IF EXISTS "Allow delete own custom categories" ON public.categories;
CREATE POLICY "Allow delete own custom categories" ON public.categories
  FOR DELETE USING (auth.uid() = user_id);

-- 2. Dukungan Lampiran Foto Struk / Bukti Transaksi pada Tabel `transactions`
ALTER TABLE public.transactions 
ADD COLUMN IF NOT EXISTS receipt_url text;

-- =========================================================================
-- Selesai! Fitur Kategori Kustom & Bukti Struk Cloud kini 100% siap digunakan.
-- =========================================================================
