-- =========================================================================
-- BarFin Admin Functions (Jalankan di Supabase SQL Editor sekali saja)
-- Mengamankan dan menyediakan API khusus untuk Admin Dashboard BarFin Web
-- Hanya email 'albars2020@gmail.com' yang memiliki hak akses eksekusi.
-- =========================================================================

-- 1. Fungsi Ringkasan Metrik Bisnis Admin
CREATE OR REPLACE FUNCTION get_admin_dashboard_stats()
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_total_users int;
  v_total_pro int;
  v_total_transactions int;
  v_total_volume numeric;
  v_requester_email text;
BEGIN
  v_requester_email := auth.jwt() ->> 'email';
  IF v_requester_email IS NULL OR v_requester_email != 'albars2020@gmail.com' THEN
    RAISE EXCEPTION 'Akses ditolak. Anda bukan Administrator BarFin.';
  END IF;

  SELECT count(*) INTO v_total_users FROM auth.users;
  SELECT count(*) INTO v_total_pro FROM auth.users WHERE (raw_user_meta_data->>'is_premium')::boolean IS TRUE;
  SELECT count(*), coalesce(sum(amount), 0) INTO v_total_transactions, v_total_volume FROM public.transactions;

  RETURN json_build_object(
    'total_users', v_total_users,
    'total_pro', v_total_pro,
    'total_revenue', (v_total_pro * 49000),
    'total_transactions', v_total_transactions,
    'total_volume', v_total_volume
  );
END;
$$;

-- 2. Fungsi Daftar Pengguna & Status Lisensi (Lengkap dengan Foto Profil & Metrik Aktivitas)
CREATE OR REPLACE FUNCTION get_admin_users_list()
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_requester_email text;
  v_result json;
BEGIN
  v_requester_email := auth.jwt() ->> 'email';
  IF v_requester_email IS NULL OR v_requester_email != 'albars2020@gmail.com' THEN
    RAISE EXCEPTION 'Akses ditolak. Anda bukan Administrator BarFin.';
  END IF;

  SELECT json_agg(
    json_build_object(
      'id', u.id,
      'email', u.email,
      'created_at', u.created_at,
      'last_sign_in_at', u.last_sign_in_at,
      'name', coalesce(u.raw_user_meta_data->>'name', split_part(u.email, '@', 1)),
      'avatar_url', u.raw_user_meta_data->>'avatar_url',
      'is_premium', coalesce((u.raw_user_meta_data->>'is_premium')::boolean, false),
      'export_count', coalesce((u.raw_user_meta_data->>'export_count')::int, 0),
      'export_month', u.raw_user_meta_data->>'export_month',
      'total_tx_count', (SELECT count(*) FROM public.transactions WHERE user_id = u.id),
      'total_tx_volume', (SELECT coalesce(sum(amount), 0) FROM public.transactions WHERE user_id = u.id)
    ) ORDER BY u.created_at DESC
  ) INTO v_result
  FROM auth.users u;

  RETURN coalesce(v_result, '[]'::json);
END;
$$;

-- 3. Fungsi Aktivasi / Nonaktifkan Lisensi PRO Pengguna
CREATE OR REPLACE FUNCTION admin_set_user_pro(target_user_id uuid, set_pro boolean)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_requester_email text;
BEGIN
  v_requester_email := auth.jwt() ->> 'email';
  IF v_requester_email IS NULL OR v_requester_email != 'albars2020@gmail.com' THEN
    RAISE EXCEPTION 'Akses ditolak. Anda bukan Administrator BarFin.';
  END IF;

  UPDATE auth.users
  SET raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb) || jsonb_build_object('is_premium', set_pro)
  WHERE id = target_user_id;

  RETURN json_build_object('success', true, 'is_premium', set_pro);
END;
$$;

-- 4. Fungsi Aktivasi Cepat via Email (Cocok untuk Pembeli WhatsApp)
CREATE OR REPLACE FUNCTION admin_activate_by_email(target_email text)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_requester_email text;
  v_target_id uuid;
  v_target_name text;
BEGIN
  v_requester_email := auth.jwt() ->> 'email';
  IF v_requester_email IS NULL OR v_requester_email != 'albars2020@gmail.com' THEN
    RAISE EXCEPTION 'Akses ditolak. Anda bukan Administrator BarFin.';
  END IF;

  SELECT id, coalesce(raw_user_meta_data->>'name', split_part(email, '@', 1))
  INTO v_target_id, v_target_name
  FROM auth.users
  WHERE lower(email) = lower(trim(target_email));

  IF v_target_id IS NULL THEN
    RETURN json_build_object(
      'success', false,
      'message', 'Pengguna dengan email tersebut belum terdaftar di BarFin.'
    );
  END IF;

  UPDATE auth.users
  SET raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb) || jsonb_build_object('is_premium', true)
  WHERE id = v_target_id;

  RETURN json_build_object(
    'success', true,
    'user_id', v_target_id,
    'name', v_target_name,
    'message', 'Berhasil mengaktifkan lisensi BarFin Premium!'
  );
END;
$$;

-- 5. Fungsi Reset Kuota Ekspor Manual Pengguna
CREATE OR REPLACE FUNCTION admin_reset_export_quota(target_user_id uuid)
RETURNS json
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth
AS $$
DECLARE
  v_requester_email text;
BEGIN
  v_requester_email := auth.jwt() ->> 'email';
  IF v_requester_email IS NULL OR v_requester_email != 'albars2020@gmail.com' THEN
    RAISE EXCEPTION 'Akses ditolak. Anda bukan Administrator BarFin.';
  END IF;

  UPDATE auth.users
  SET raw_user_meta_data = coalesce(raw_user_meta_data, '{}'::jsonb) || jsonb_build_object('export_count', 0)
  WHERE id = target_user_id;

  RETURN json_build_object('success', true, 'message', 'Kuota ekspor berhasil direset menjadi 3x!');
END;
$$;

