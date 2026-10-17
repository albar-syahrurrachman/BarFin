import { createClient } from '@supabase/supabase-js';

const supabaseUrl =
  process.env.NEXT_PUBLIC_SUPABASE_URL ||
  'https://ywmodspxtqpgdevdyzfm.supabase.co';
const supabaseAnonKey =
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ||
  'sb_publishable_8A3k0zMp0z2XqFvkhGd2Zw_Jl_bcmXN';

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
