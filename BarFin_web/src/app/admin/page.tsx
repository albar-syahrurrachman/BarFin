'use client';

import { useState, useEffect, useCallback } from 'react';
import Image from 'next/image';
import { supabase } from '@/lib/supabase';
import {
  Users,
  Crown,
  DollarSign,
  ReceiptText,
  Search,
  CheckCircle2,
  XCircle,
  Copy,
  LogOut,
  RefreshCw,
  Sparkles,
  ShieldCheck,
  TrendingUp,
  Download,
  Eye,
  EyeOff,
  X,
  Calendar,
  Clock,
  RotateCcw,
  ExternalLink,
  Megaphone,
  Trash2,
  Power,
} from 'lucide-react';

interface AdminStats {
  total_users: number;
  total_pro: number;
  total_revenue: number;
  total_transactions: number;
  total_volume: number;
}

interface UserItem {
  id: string;
  email: string;
  name: string;
  avatar_url?: string | null;
  created_at: string;
  last_sign_in_at?: string;
  is_premium: boolean;
  export_count: number;
  export_month?: string;
  total_tx_count?: number;
  total_tx_volume?: number;
}

type AnnouncementType = 'update' | 'maintenance' | 'bugfix' | 'info';

interface AnnouncementItem {
  id: string;
  title: string;
  message: string;
  type: AnnouncementType;
  action_url: string | null;
  action_label: string | null;
  is_active: boolean;
  created_at: string;
}

function mapAdminError(error: unknown): string {
  const message = error instanceof Error ? error.message : String(error);
  const normalizedMessage = message.toLowerCase();

  if (
    normalizedMessage.includes('failed to fetch') ||
    normalizedMessage.includes('fetch failed') ||
    normalizedMessage.includes('network') ||
    normalizedMessage.includes('connection')
  ) {
    return 'Gagal terhubung ke server. Periksa koneksi internet Anda atau coba beberapa saat lagi.';
  }

  if (normalizedMessage.includes('invalid login credentials')) {
    return 'Email atau kata sandi administrator salah. Silakan periksa kembali.';
  }

  if (normalizedMessage.includes('email not confirmed')) {
    return 'Email administrator belum dikonfirmasi.';
  }

  if (
    normalizedMessage.includes('too many requests') ||
    normalizedMessage.includes('rate limit')
  ) {
    return 'Terlalu banyak percobaan masuk. Mohon tunggu beberapa saat sebelum mencoba lagi.';
  }

  if (
    normalizedMessage.includes('bukan administrator') ||
    normalizedMessage.includes('not an admin') ||
    normalizedMessage.includes('not admin') ||
    normalizedMessage.includes('access denied') ||
    normalizedMessage.includes('permission denied')
  ) {
    return 'Akses ditolak. Akun ini tidak memiliki hak akses Administrator BarFin.';
  }

  return 'Terjadi kendala pada sistem. Silakan muat ulang halaman atau coba lagi.';
}

export default function AdminDashboardPage() {
  const [session, setSession] = useState<unknown | null>(null);
  const [isAdmin, setIsAdmin] = useState<boolean>(false);
  const [isCheckingAuth, setIsCheckingAuth] = useState<boolean>(true);

  // Login form states
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [loginError, setLoginError] = useState<string | null>(null);
  const [isLoggingIn, setIsLoggingIn] = useState(false);

  // Dashboard states
  const [stats, setStats] = useState<AdminStats>({
    total_users: 0,
    total_pro: 0,
    total_revenue: 0,
    total_transactions: 0,
    total_volume: 0,
  });
  const [users, setUsers] = useState<UserItem[]>([]);
  const [isLoadingData, setIsLoadingData] = useState(false);
  const [searchQuery, setSearchQuery] = useState('');
  const [filterType, setFilterType] = useState<'all' | 'pro' | 'free'>('all');
  const [activeDashboardTab, setActiveDashboardTab] = useState<'users' | 'announcements'>('users');
  const [announcements, setAnnouncements] = useState<AnnouncementItem[]>([]);
  const [isLoadingAnnouncements, setIsLoadingAnnouncements] = useState(false);
  const [isSavingAnnouncement, setIsSavingAnnouncement] = useState(false);
  const [announcementError, setAnnouncementError] = useState<string | null>(null);
  const [announcementSuccess, setAnnouncementSuccess] = useState<string | null>(null);
  const [announcementTitle, setAnnouncementTitle] = useState('');
  const [announcementMessage, setAnnouncementMessage] = useState('');
  const [announcementType, setAnnouncementType] = useState<AnnouncementType>('info');
  const [announcementActionUrl, setAnnouncementActionUrl] = useState('');
  const [announcementActionLabel, setAnnouncementActionLabel] = useState('');
  const [announcementIsActive, setAnnouncementIsActive] = useState(true);

  useEffect(() => {
    if (!announcementSuccess) return;

    const timeoutId = window.setTimeout(() => {
      setAnnouncementSuccess(null);
    }, 4000);

    return () => window.clearTimeout(timeoutId);
  }, [announcementSuccess]);

  // Quick WhatsApp activator states
  const [quickEmail, setQuickEmail] = useState('');
  const [isActivatingQuick, setIsActivatingQuick] = useState(false);
  const [quickResult, setQuickResult] = useState<{
    success: boolean;
    name?: string;
    message: string;
  } | null>(null);
  const [copiedWa, setCopiedWa] = useState(false);

  // User detail modal states
  const [selectedUser, setSelectedUser] = useState<UserItem | null>(null);
  const [isResettingQuota, setIsResettingQuota] = useState(false);
  const [copiedUserId, setCopiedUserId] = useState(false);

  // Check auth session
  useEffect(() => {
    async function checkCurrentSession() {
      try {
        const { data } = await supabase.auth.getSession();
        if (data.session) {
          setSession(data.session);
          if (data.session.user.email === 'albars2020@gmail.com') {
            setIsAdmin(true);
          } else {
            setIsAdmin(false);
          }
        }
      } finally {
        setIsCheckingAuth(false);
      }
    }
    checkCurrentSession();
  }, []);

  const loadDashboardData = useCallback(async () => {
    setIsLoadingData(true);
    try {
      // 1. Load Stats
      const { data: statsData, error: statsErr } = await supabase.rpc(
        'get_admin_dashboard_stats'
      );
      if (!statsErr && statsData) {
        setStats(statsData as AdminStats);
      }

      // 2. Load Users
      const { data: usersData, error: usersErr } = await supabase.rpc(
        'get_admin_users_list'
      );
      if (!usersErr && usersData) {
        setUsers(usersData as UserItem[]);
      }
    } catch (err) {
      console.error('Error loading admin data:', err);
    } finally {
      setIsLoadingData(false);
    }
  }, []);

  const loadAnnouncements = useCallback(async () => {
    setIsLoadingAnnouncements(true);
    setAnnouncementError(null);
    try {
      const { data, error } = await supabase
        .from('app_announcements')
        .select('id, title, message, type, action_url, action_label, is_active, created_at')
        .order('created_at', { ascending: false });
      if (error) throw error;
      setAnnouncements((data ?? []) as AnnouncementItem[]);
    } catch (err) {
      setAnnouncementError(mapAdminError(err));
    } finally {
      setIsLoadingAnnouncements(false);
    }
  }, []);

  // Fetch data on admin authenticated
  useEffect(() => {
    if (!isAdmin) return;
    const timeoutId = window.setTimeout(() => {
      void loadDashboardData();
      void loadAnnouncements();
    }, 0);
    return () => window.clearTimeout(timeoutId);
  }, [isAdmin, loadDashboardData, loadAnnouncements]);

  async function handleCreateAnnouncement(e: React.FormEvent) {
    e.preventDefault();
    setAnnouncementError(null);
    setAnnouncementSuccess(null);
    setIsSavingAnnouncement(true);
    try {
      const actionUrl = announcementActionUrl.trim();
      const announcement = {
        title: announcementTitle.trim(),
        message: announcementMessage.trim(),
        type: announcementType,
        action_url: actionUrl || null,
        action_label: actionUrl
          ? announcementActionLabel.trim() ||
            (announcementType === 'update' ? 'Unduh Pembaruan' : 'Buka Tautan')
          : null,
        is_active: announcementIsActive,
      };
      const { error } = await supabase
        .from('app_announcements')
        .insert(announcement);
      if (error) throw error;

      setAnnouncementTitle('');
      setAnnouncementMessage('');
      setAnnouncementType('info');
      setAnnouncementActionUrl('');
      setAnnouncementActionLabel('');
      setAnnouncementIsActive(true);
      await loadAnnouncements();

      if (announcement.is_active) {
        try {
          const { data } = await supabase.auth.getSession();
          if (!data.session) {
            throw new Error('Sesi admin berakhir. Silakan masuk kembali.');
          }

          const response = await fetch('/api/admin/broadcast', {
            method: 'POST',
            headers: {
              'Content-Type': 'application/json',
              Authorization: `Bearer ${data.session.access_token}`,
            },
            body: JSON.stringify({
              title: announcement.title,
              message: announcement.message,
              type: announcement.type,
              action_url: announcement.action_url,
              action_label: announcement.action_label,
            }),
          });
          const result = (await response.json().catch(() => null)) as
            | { error?: unknown }
            | null;
          if (!response.ok) {
            throw new Error(
              typeof result?.error === 'string'
                ? result.error
                : 'Server gagal mengirim push notifikasi.',
            );
          }
        } catch (error) {
          setAnnouncementError(
            `Pengumuman tersimpan, tetapi push notifikasi FCM gagal. ${mapAdminError(error)}`,
          );
          return;
        }

        setAnnouncementSuccess(
          'Pengumuman dan push notifikasi FCM berhasil dipublikasikan.',
        );
      } else {
        setAnnouncementSuccess(
          'Pengumuman berhasil disimpan dalam status nonaktif.',
        );
      }
    } catch (err) {
      setAnnouncementError(mapAdminError(err));
    } finally {
      setIsSavingAnnouncement(false);
    }
  }

  async function handleToggleAnnouncement(item: AnnouncementItem) {
    setAnnouncementError(null);
    try {
      const { error } = await supabase
        .from('app_announcements')
        .update({ is_active: !item.is_active })
        .eq('id', item.id);
      if (error) throw error;
      await loadAnnouncements();
    } catch (err) {
      setAnnouncementError(mapAdminError(err));
    }
  }

  async function handleDeleteAnnouncement(item: AnnouncementItem) {
    if (!window.confirm(`Hapus pengumuman "${item.title}"?`)) return;
    setAnnouncementError(null);
    try {
      const { error } = await supabase
        .from('app_announcements')
        .delete()
        .eq('id', item.id);
      if (error) throw error;
      await loadAnnouncements();
    } catch (err) {
      setAnnouncementError(mapAdminError(err));
    }
  }

  // Handle Login
  async function handleLogin(e: React.FormEvent) {
    e.preventDefault();
    if (!email.trim() || !password) {
      setLoginError('Harap masukkan email dan kata sandi administrator terlebih dahulu.');
      return;
    }

    setLoginError(null);
    setIsLoggingIn(true);

    try {
      const { data, error } = await supabase.auth.signInWithPassword({
        email: email.trim(),
        password,
      });

      if (error) throw error;

      if (data.user?.email !== 'albars2020@gmail.com') {
        await supabase.auth.signOut();
        setLoginError(
          'Akses ditolak. Akun ini tidak memiliki hak akses Administrator BarFin.',
        );
        return;
      }

      setSession(data.session);
      setIsAdmin(true);
    } catch (err: unknown) {
      setLoginError(mapAdminError(err));
    } finally {
      setIsLoggingIn(false);
    }
  }

  // Handle Logout
  async function handleLogout() {
    await supabase.auth.signOut();
    setSession(null);
    setIsAdmin(false);
  }

  // Handle Quick Activation for WhatsApp Buyer
  async function handleQuickActivate(e: React.FormEvent) {
    e.preventDefault();
    if (!quickEmail.trim()) return;

    setIsActivatingQuick(true);
    setQuickResult(null);
    setCopiedWa(false);

    try {
      const { data, error } = await supabase.rpc('admin_activate_by_email', {
        target_email: quickEmail.trim(),
      });

      if (error) throw error;
      const result = data as { success: boolean; name?: string; message: string };
      if (result.success) {
        const buyerName = result.name || quickEmail.trim();
        setQuickResult({
          ...result,
          message: `Berhasil mengaktifkan status BarFin Premium seumur hidup untuk ${buyerName}!`,
        });
        setQuickEmail('');
        loadDashboardData();
      } else {
        const message = result.message.toLowerCase();
        setQuickResult({
          ...result,
          message:
            message.includes('tidak ditemukan') ||
            message.includes('belum terdaftar') ||
            message.includes('not found') ||
            message.includes('does not exist')
              ? 'Pengguna dengan email tersebut belum terdaftar di BarFin. Periksa kembali alamat email yang dimasukkan.'
              : mapAdminError(result.message),
        });
      }
    } catch (err: unknown) {
      setQuickResult({
        success: false,
        message: mapAdminError(err),
      });
    } finally {
      setIsActivatingQuick(false);
    }
  }

  // Handle Toggle PRO from table or modal
  async function handleTogglePro(userId: string, currentPro: boolean, userEmail?: string) {
    if (userEmail && userEmail.toLowerCase() === 'albars2020@gmail.com') {
      alert('Akun Owner BarFin memiliki status PRO permanen dan tidak dapat dicabut demi keamanan.');
      return;
    }

    const confirmMsg = currentPro
      ? 'Yakin ingin mencabut status PRO dari pengguna ini?'
      : 'Aktifkan status BarFin Premium seumur hidup untuk pengguna ini?';

    if (!window.confirm(confirmMsg)) return;

    try {
      const { error } = await supabase.rpc('admin_set_user_pro', {
        target_user_id: userId,
        set_pro: !currentPro,
      });
      if (error) throw error;
      loadDashboardData();
      if (selectedUser && selectedUser.id === userId) {
        setSelectedUser((prev) => (prev ? { ...prev, is_premium: !currentPro } : null));
      }
    } catch {
      alert('Gagal memperbarui status pengguna. Silakan coba lagi.');
    }
  }

  // Handle Reset Export Quota
  async function handleResetQuota(userId: string) {
    if (!window.confirm('Reset sisa kuota ekspor pengguna ini menjadi 3x lagi untuk bulan ini?')) return;
    setIsResettingQuota(true);
    try {
      const { error } = await supabase.rpc('admin_reset_export_quota', {
        target_user_id: userId,
      });
      if (error) throw error;
      alert('Berhasil! Kuota ekspor pengguna telah dikembalikan menjadi 3x.');
      loadDashboardData();
      if (selectedUser && selectedUser.id === userId) {
        setSelectedUser((prev) => (prev ? { ...prev, export_count: 0 } : null));
      }
    } catch {
      alert('Gagal mereset kuota ekspor pengguna. Silakan coba lagi.');
    } finally {
      setIsResettingQuota(false);
    }
  }

  // Copy WhatsApp Reply
  function copyWaMessage(buyerName: string) {
    const text = `Halo Kak ${buyerName}, terima kasih atas pembayarannya! 🙏✨\n\nAkun BarFin kamu sudah resmi kami aktifkan sebagai *BarFin Premium Lifetime (Seumur Hidup)* 👑.\n\nSilakan buka/restart aplikasi BarFin kamu untuk menikmati fitur ekspor Excel tanpa batas dan badge PRO di profil.\n\nSelamat mengelola keuangan dengan BarFin! 🚀`;
    navigator.clipboard.writeText(text);
    setCopiedWa(true);
    setTimeout(() => setCopiedWa(false), 3000);
  }

  // Filtered users
  const filteredUsers = users.filter((u) => {
    const matchesQuery =
      u.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      u.email.toLowerCase().includes(searchQuery.toLowerCase());
    if (filterType === 'pro') return matchesQuery && u.is_premium;
    if (filterType === 'free') return matchesQuery && !u.is_premium;
    return matchesQuery;
  });

  // Export Users to CSV
  function exportUsersCSV() {
    if (users.length === 0) return;
    const headers = ['ID', 'Nama', 'Email', 'Status', 'Tanggal Daftar', 'Sisa Kuota'];
    const rows = users.map((u) => [
      u.id,
      `"${u.name}"`,
      u.email,
      u.is_premium ? 'PRO' : 'FREE',
      u.created_at,
      u.is_premium ? 'UNLIMITED' : `${3 - (u.export_count || 0)}x`,
    ]);
    const csvContent =
      'data:text/csv;charset=utf-8,' +
      [headers.join(','), ...rows.map((e) => e.join(','))].join('\n');
    const encodedUri = encodeURI(csvContent);
    const link = document.createElement('a');
    link.setAttribute('href', encodedUri);
    link.setAttribute('download', `barfin_users_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  }

  if (isCheckingAuth) {
    return (
      <div className="min-h-screen bg-[#0A1128] flex items-center justify-center text-white">
        <RefreshCw className="w-8 h-8 animate-spin text-[#F59E0B]" />
      </div>
    );
  }

  // If not logged in or not admin, show Login screen
  if (!session || !isAdmin) {
    return (
      <div className="min-h-screen bg-gradient-to-b from-[#0F1E3D] to-[#090D1A] flex items-center justify-center p-4">
        <div className="w-full max-w-md bg-[#131E3A] border border-[#F59E0B]/30 rounded-2xl p-8 shadow-2xl backdrop-blur-sm">
          <div className="text-center mb-8">
            <div className="relative w-20 h-20 mx-auto mb-4">
              <Image
                src="/logo.png"
                alt="BarFin Logo"
                width={80}
                height={80}
                className="w-20 h-20 rounded-2xl shadow-xl shadow-black/40 border-2 border-[#F59E0B]/40 object-cover"
                priority
              />
              <div className="absolute -bottom-1 -right-1 bg-[#F59E0B] p-1 rounded-full text-[#0A1128] shadow-md">
                <Crown className="w-3.5 h-3.5" />
              </div>
            </div>
            <h1 className="text-2xl font-bold text-white tracking-tight">BarFin Admin Panel</h1>
            <p className="text-sm text-slate-400 mt-1">
              Pusat Kontrol Bisnis & Manajemen Lisensi
            </p>
          </div>

          {loginError && (
            <div className="mb-6 p-4 rounded-xl bg-red-500/10 border border-red-500/30 text-red-400 text-sm flex items-center gap-2">
              <XCircle className="w-5 h-5 shrink-0" />
              <span>{loginError}</span>
            </div>
          )}

          <form onSubmit={handleLogin} className="space-y-5">
            <div>
              <label className="block text-xs font-semibold uppercase tracking-wider text-slate-300 mb-2">
                Email Administrator
              </label>
              <input
                type="email"
                required
                value={email}
                onChange={(e) => {
                  setEmail(e.target.value);
                  if (loginError) setLoginError(null);
                }}
                placeholder="nama@domain.com"
                className="w-full px-4 py-3 bg-[#0B132B] border border-slate-700 rounded-xl text-white placeholder-slate-500 focus:outline-none focus:border-[#F59E0B] focus:ring-1 focus:ring-[#F59E0B]"
              />
            </div>

            <div>
              <label className="block text-xs font-semibold uppercase tracking-wider text-slate-300 mb-2">
                Kata Sandi
              </label>
              <div className="relative">
                <input
                  type={showPassword ? 'text' : 'password'}
                  required
                  value={password}
                  onChange={(e) => {
                    setPassword(e.target.value);
                    if (loginError) setLoginError(null);
                  }}
                  placeholder="Masukkan kata sandi..."
                  className="w-full pl-4 pr-11 py-3 bg-[#0B132B] border border-slate-700 rounded-xl text-white placeholder-slate-500 focus:outline-none focus:border-[#F59E0B] focus:ring-1 focus:ring-[#F59E0B]"
                />
                <button
                  type="button"
                  onClick={() => setShowPassword(!showPassword)}
                  className="absolute right-3.5 top-1/2 -translate-y-1/2 text-slate-400 hover:text-white transition focus:outline-none"
                  title={showPassword ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi'}
                >
                  {showPassword ? (
                    <EyeOff className="w-5 h-5" />
                  ) : (
                    <Eye className="w-5 h-5" />
                  )}
                </button>
              </div>
            </div>

            <button
              type="submit"
              disabled={isLoggingIn}
              className="w-full py-3.5 bg-[#F59E0B] hover:bg-[#D97706] text-[#0A1128] font-bold rounded-xl transition duration-200 shadow-lg shadow-[#F59E0B]/20 flex items-center justify-center gap-2 disabled:opacity-50"
            >
              {isLoggingIn ? (
                <RefreshCw className="w-5 h-5 animate-spin" />
              ) : (
                <>
                  <ShieldCheck className="w-5 h-5" />
                  <span>Masuk ke Dashboard Admin</span>
                </>
              )}
            </button>
          </form>

          <p className="mt-8 text-center text-xs text-slate-500">
            Akses dibatasi secara ketat hanya untuk pemilik akun BarFin.
          </p>
        </div>
      </div>
    );
  }

  // Admin Dashboard View
  const conversionRate =
    stats.total_users > 0
      ? ((stats.total_pro / stats.total_users) * 100).toFixed(1)
      : '0';

  return (
    <div className="min-h-screen bg-gradient-to-b from-[#0B132B] to-[#080D1A] text-slate-100">
      {/* Top Navigation */}
      <header className="border-b border-slate-800 bg-[#0F1E3D]/80 backdrop-blur-md sticky top-0 z-30">
        <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 h-16 flex items-center justify-between">
          <div className="flex items-center gap-3">
            <Image
              src="/logo.png"
              alt="BarFin Logo"
              width={40}
              height={40}
              className="w-10 h-10 rounded-xl border border-[#F59E0B]/40 shadow-md object-cover"
            />
            <div>
              <span className="font-bold text-lg text-white">BarFin</span>
              <span className="ml-2 text-xs px-2 py-0.5 rounded-full bg-[#F59E0B]/20 text-[#F59E0B] font-semibold border border-[#F59E0B]/30">
                ADMIN
              </span>
            </div>
          </div>

          <div className="flex items-center gap-3">
            <button
              onClick={loadDashboardData}
              disabled={isLoadingData}
              title="Perbarui Data"
              className="p-2 text-slate-400 hover:text-white rounded-lg hover:bg-slate-800 transition"
            >
              <RefreshCw className={`w-5 h-5 ${isLoadingData ? 'animate-spin' : ''}`} />
            </button>
            <div className="hidden sm:block text-right">
              <p className="text-xs text-slate-400">Masuk sebagai Owner</p>
              <p className="text-xs font-semibold text-white">albars2020@gmail.com</p>
            </div>
            <button
              onClick={handleLogout}
              className="flex items-center gap-1.5 px-3 py-1.5 rounded-lg bg-red-500/10 hover:bg-red-500/20 text-red-400 text-xs font-semibold border border-red-500/30 transition"
            >
              <LogOut className="w-4 h-4" />
              <span>Keluar</span>
            </button>
          </div>
        </div>
      </header>

      {/* Main Content */}
      <main className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 py-8 space-y-8">
        {/* Metric Cards */}
        <section className="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
          {/* Card 1: Total Users */}
          <div className="bg-[#131E3A] border border-slate-800 p-5 rounded-2xl shadow-sm">
            <div className="flex items-center justify-between">
              <span className="text-xs uppercase font-bold text-slate-400 tracking-wider">
                Total Pengguna
              </span>
              <div className="w-9 h-9 rounded-lg bg-blue-500/15 flex items-center justify-center text-blue-400">
                <Users className="w-5 h-5" />
              </div>
            </div>
            <p className="text-3xl font-extrabold text-white mt-3">{stats.total_users}</p>
            <p className="text-xs text-slate-400 mt-1">Akun terdaftar di database</p>
          </div>

          {/* Card 2: Total PRO Members */}
          <div className="bg-[#131E3A] border border-[#F59E0B]/30 p-5 rounded-2xl shadow-sm relative overflow-hidden">
            <div className="flex items-center justify-between">
              <span className="text-xs uppercase font-bold text-[#F59E0B] tracking-wider">
                Member PRO Aktif
              </span>
              <div className="w-9 h-9 rounded-lg bg-[#F59E0B]/15 flex items-center justify-center text-[#F59E0B]">
                <Crown className="w-5 h-5" />
              </div>
            </div>
            <p className="text-3xl font-extrabold text-[#F59E0B] mt-3">{stats.total_pro}</p>
            <div className="flex items-center gap-1 text-xs text-emerald-400 mt-1 font-medium">
              <TrendingUp className="w-3.5 h-3.5" />
              <span>Konversi: {conversionRate}%</span>
            </div>
          </div>

          {/* Card 3: Total Omzet Penjualan */}
          <div className="bg-[#131E3A] border border-slate-800 p-5 rounded-2xl shadow-sm">
            <div className="flex items-center justify-between">
              <span className="text-xs uppercase font-bold text-slate-400 tracking-wider">
                Total Omzet Penjualan
              </span>
              <div className="w-9 h-9 rounded-lg bg-emerald-500/15 flex items-center justify-center text-emerald-400">
                <DollarSign className="w-5 h-5" />
              </div>
            </div>
            <p className="text-3xl font-extrabold text-emerald-400 mt-3">
              Rp {stats.total_revenue.toLocaleString('id-ID')}
            </p>
            <p className="text-xs text-slate-400 mt-1">Dari {stats.total_pro} lisensi seumur hidup</p>
          </div>

          {/* Card 4: Total Transaksi Keuangan */}
          <div className="bg-[#131E3A] border border-slate-800 p-5 rounded-2xl shadow-sm">
            <div className="flex items-center justify-between">
              <span className="text-xs uppercase font-bold text-slate-400 tracking-wider">
                Transaksi Dicatat
              </span>
              <div className="w-9 h-9 rounded-lg bg-indigo-500/15 flex items-center justify-center text-indigo-400">
                <ReceiptText className="w-5 h-5" />
              </div>
            </div>
            <p className="text-3xl font-extrabold text-white mt-3">
              {stats.total_transactions}
            </p>
            <p className="text-xs text-slate-400 mt-1">Aktivitas keuangan pengguna</p>
          </div>
        </section>

        <nav
          aria-label="Navigasi dashboard"
          className="flex flex-wrap gap-2 border-b border-slate-800 pb-3"
        >
          <button
            type="button"
            onClick={() => setActiveDashboardTab('users')}
            className={`rounded-xl px-4 py-2.5 text-sm font-semibold transition ${
              activeDashboardTab === 'users'
                ? 'bg-blue-600 text-white shadow-lg shadow-blue-950/40'
                : 'bg-[#131E3A] text-slate-300 hover:bg-slate-800'
            }`}
          >
            👥 Manajemen Pengguna
          </button>
          <button
            type="button"
            onClick={() => setActiveDashboardTab('announcements')}
            className={`rounded-xl px-4 py-2.5 text-sm font-semibold transition ${
              activeDashboardTab === 'announcements'
                ? 'bg-blue-600 text-white shadow-lg shadow-blue-950/40'
                : 'bg-[#131E3A] text-slate-300 hover:bg-slate-800'
            }`}
          >
            📢 Broadcast Pengumuman &amp; Notifikasi
          </button>
        </nav>

        {activeDashboardTab === 'users' ? (
          <>
        {/* Quick WhatsApp Buyer Activator */}
        <section className="bg-gradient-to-r from-[#172554] via-[#1E3A8A]/70 to-[#0F1E3D] border border-blue-500/30 rounded-2xl p-6 shadow-xl">
          <div className="flex items-center gap-2 mb-2 text-[#F59E0B]">
            <Sparkles className="w-5 h-5" />
            <h2 className="text-lg font-bold text-white">
              Aktivasi Cepat Pembeli WhatsApp (5 Detik)
            </h2>
          </div>
          <p className="text-sm text-slate-300 mb-5">
            Ada pembeli transfer via WhatsApp? Masukkan email mereka di bawah untuk langsung
            mengaktifkan lisensi PRO Lifetime tanpa perlu sentuh SQL atau database.
          </p>

          <form onSubmit={handleQuickActivate} className="flex flex-col sm:flex-row gap-3">
            <input
              type="email"
              required
              value={quickEmail}
              onChange={(e) => setQuickEmail(e.target.value)}
              placeholder="Ketik email pembeli (contoh: pembeli@gmail.com)..."
              className="flex-1 px-4 py-3 bg-[#0B132B]/90 border border-blue-400/40 rounded-xl text-white placeholder-slate-400 focus:outline-none focus:border-[#F59E0B]"
            />
            <button
              type="submit"
              disabled={isActivatingQuick}
              className="px-6 py-3 bg-[#F59E0B] hover:bg-[#D97706] text-[#0A1128] font-bold rounded-xl transition duration-150 flex items-center justify-center gap-2 shadow-lg disabled:opacity-50"
            >
              {isActivatingQuick ? (
                <RefreshCw className="w-5 h-5 animate-spin" />
              ) : (
                <>
                  <Crown className="w-4 h-4" />
                  <span>Jadikan Member PRO 👑</span>
                </>
              )}
            </button>
          </form>

          {/* Result Alert with 1-Click WhatsApp Copy */}
          {quickResult && (
            <div
              className={`mt-4 p-4 rounded-xl border flex flex-col sm:flex-row items-start sm:items-center justify-between gap-3 ${
                quickResult.success
                  ? 'bg-emerald-500/10 border-emerald-500/30 text-emerald-300'
                  : 'bg-red-500/10 border-red-500/30 text-red-300'
              }`}
            >
              <div className="flex items-center gap-2">
                {quickResult.success ? (
                  <CheckCircle2 className="w-5 h-5 text-emerald-400 shrink-0" />
                ) : (
                  <XCircle className="w-5 h-5 text-red-400 shrink-0" />
                )}
                <div>
                  <span className="font-semibold">{quickResult.message}</span>
                  {quickResult.name && (
                    <span className="ml-2 text-xs text-slate-300">
                      (Nama Pengguna: <strong>{quickResult.name}</strong>)
                    </span>
                  )}
                </div>
              </div>

              {quickResult.success && (
                <button
                  onClick={() => copyWaMessage(quickResult.name || 'Pengguna')}
                  className="px-3.5 py-1.5 bg-emerald-500 hover:bg-emerald-600 text-slate-950 text-xs font-bold rounded-lg flex items-center gap-1.5 transition shrink-0"
                >
                  <Copy className="w-3.5 h-3.5" />
                  <span>{copiedWa ? 'Tersalin!' : 'Salin Pesan Balasan WA'}</span>
                </button>
              )}
            </div>
          )}
        </section>

        {/* User Management Table */}
        <section className="bg-[#131E3A] border border-slate-800 rounded-2xl overflow-hidden shadow-xl">
          {/* Table Header Controls */}
          <div className="p-5 border-b border-slate-800 flex flex-col md:flex-row items-stretch md:items-center justify-between gap-4">
            <div>
              <h2 className="text-lg font-bold text-white flex items-center gap-2">
                <span>Daftar Pengguna & Status Lisensi</span>
                <span className="text-xs px-2.5 py-0.5 rounded-full bg-slate-800 text-slate-300">
                  {filteredUsers.length} pengguna
                </span>
              </h2>
              <p className="text-xs text-slate-400 mt-0.5">
                Kelola status PRO dan sisa kuota ekspor bulanan masing-masing pengguna
              </p>
            </div>

            <div className="flex flex-wrap items-center gap-3">
              {/* Search bar */}
              <div className="relative flex-1 sm:w-64">
                <Search className="w-4 h-4 text-slate-400 absolute left-3 top-1/2 -translate-y-1/2" />
                <input
                  type="text"
                  value={searchQuery}
                  onChange={(e) => setSearchQuery(e.target.value)}
                  placeholder="Cari nama atau email..."
                  className="w-full pl-9 pr-4 py-2 bg-[#0B132B] border border-slate-700 rounded-xl text-xs text-white placeholder-slate-500 focus:outline-none focus:border-[#F59E0B]"
                />
              </div>

              {/* Filter Tabs */}
              <div className="flex bg-[#0B132B] p-1 rounded-xl border border-slate-700 text-xs">
                <button
                  onClick={() => setFilterType('all')}
                  className={`px-3 py-1.5 rounded-lg transition font-medium ${
                    filterType === 'all'
                      ? 'bg-blue-600 text-white'
                      : 'text-slate-400 hover:text-white'
                  }`}
                >
                  Semua
                </button>
                <button
                  onClick={() => setFilterType('pro')}
                  className={`px-3 py-1.5 rounded-lg transition font-medium ${
                    filterType === 'pro'
                      ? 'bg-[#F59E0B] text-[#0A1128] font-bold'
                      : 'text-slate-400 hover:text-white'
                  }`}
                >
                  👑 PRO
                </button>
                <button
                  onClick={() => setFilterType('free')}
                  className={`px-3 py-1.5 rounded-lg transition font-medium ${
                    filterType === 'free'
                      ? 'bg-slate-700 text-white'
                      : 'text-slate-400 hover:text-white'
                  }`}
                >
                  Free
                </button>
              </div>

              {/* Export to CSV button */}
              <button
                onClick={exportUsersCSV}
                title="Unduh CSV"
                className="p-2 bg-slate-800 hover:bg-slate-700 text-slate-200 rounded-xl border border-slate-700 transition flex items-center gap-1.5 text-xs font-semibold"
              >
                <Download className="w-4 h-4" />
                <span className="hidden sm:inline">CSV</span>
              </button>
            </div>
          </div>

          {/* Table */}
          <div className="overflow-x-auto">
            <table className="w-full text-left text-sm text-slate-300">
              <thead className="bg-[#0B132B] text-xs uppercase tracking-wider text-slate-400 border-b border-slate-800">
                <tr>
                  <th className="py-3.5 px-5 font-semibold">Pengguna</th>
                  <th className="py-3.5 px-5 font-semibold">Status Lisensi</th>
                  <th className="py-3.5 px-5 font-semibold">Sisa Kuota Ekspor</th>
                  <th className="py-3.5 px-5 font-semibold">Terdaftar</th>
                  <th className="py-3.5 px-5 font-semibold text-right">Aksi</th>
                </tr>
              </thead>
              <tbody className="divide-y divide-slate-800/60">
                {filteredUsers.length === 0 ? (
                  <tr>
                    <td colSpan={5} className="py-12 text-center text-slate-500">
                      Tidak ada pengguna yang cocok dengan kriteria pencarian.
                    </td>
                  </tr>
                ) : (
                  filteredUsers.map((u) => {
                    const remainingQuota = 3 - (u.export_count || 0);
                    return (
                      <tr
                        key={u.id}
                        className="hover:bg-slate-800/30 transition duration-150"
                      >
                        {/* Name, Avatar & Email */}
                        <td className="py-4 px-5">
                          <div
                            onClick={() => setSelectedUser(u)}
                            className="flex items-center gap-3 cursor-pointer group"
                            title="Klik untuk melihat detail profil lengkap"
                          >
                            {u.avatar_url ? (
                              <Image
                                src={u.avatar_url}
                                alt={u.name}
                                width={36}
                                height={36}
                                unoptimized
                                className="w-9 h-9 rounded-full object-cover border border-[#F59E0B]/50 shrink-0 shadow-sm group-hover:scale-105 transition"
                              />
                            ) : (
                              <div className="w-9 h-9 rounded-full bg-gradient-to-tr from-blue-600 to-indigo-600 text-white flex items-center justify-center font-bold text-xs uppercase shrink-0 group-hover:scale-105 transition">
                                {u.name ? u.name.slice(0, 2) : 'BF'}
                              </div>
                            )}
                            <div className="min-w-0">
                              <p className="font-semibold text-white group-hover:text-[#F59E0B] transition truncate max-w-[200px]">
                                {u.name}
                              </p>
                              <p className="text-xs text-slate-400 truncate max-w-[200px]">
                                {u.email}
                              </p>
                            </div>
                          </div>
                        </td>

                        {/* PRO Status */}
                        <td className="py-4 px-5">
                          {u.email.toLowerCase() === 'albars2020@gmail.com' ? (
                            <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-bold bg-[#F59E0B]/20 text-[#F59E0B] border border-[#F59E0B]/40">
                              <Crown className="w-3.5 h-3.5" />
                              <span>OWNER PRO</span>
                            </span>
                          ) : u.is_premium ? (
                            <span className="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full text-xs font-bold bg-[#F59E0B]/15 text-[#F59E0B] border border-[#F59E0B]/30">
                              <Crown className="w-3.5 h-3.5" />
                              <span>PRO LIFETIME</span>
                            </span>
                          ) : (
                            <span className="inline-flex items-center px-2.5 py-1 rounded-full text-xs font-semibold bg-slate-800 text-slate-400 border border-slate-700">
                              FREE USER
                            </span>
                          )}
                        </td>

                        {/* Export Quota */}
                        <td className="py-4 px-5">
                          {u.is_premium ? (
                            <span className="text-xs font-semibold text-emerald-400">
                              ♾️ Unlimited
                            </span>
                          ) : remainingQuota > 0 ? (
                            <div className="flex items-center gap-2">
                              <span className="text-xs text-slate-300">
                                <strong>{remainingQuota}x</strong> sisa bulan ini
                              </span>
                              <button
                                onClick={() => handleResetQuota(u.id)}
                                disabled={isResettingQuota}
                                title="Reset kuota ke 3x"
                                className="p-1 rounded bg-slate-800 hover:bg-slate-700 text-blue-400 transition"
                              >
                                <RotateCcw className="w-3 h-3" />
                              </button>
                            </div>
                          ) : (
                            <div className="flex items-center gap-2">
                              <span className="text-xs font-bold text-red-400">
                                Habis (0x sisa)
                              </span>
                              <button
                                onClick={() => handleResetQuota(u.id)}
                                disabled={isResettingQuota}
                                title="Beri bonus reset kuota 3x"
                                className="px-1.5 py-0.5 rounded bg-blue-600 hover:bg-blue-500 text-white text-[10px] font-bold transition flex items-center gap-1"
                              >
                                <RotateCcw className="w-2.5 h-2.5" />
                                <span>+3x</span>
                              </button>
                            </div>
                          )}
                        </td>

                        {/* Join Date */}
                        <td className="py-4 px-5 text-xs text-slate-400">
                          {new Date(u.created_at).toLocaleDateString('id-ID', {
                            day: 'numeric',
                            month: 'short',
                            year: 'numeric',
                          })}
                        </td>

                        {/* Actions */}
                        <td className="py-4 px-5 text-right">
                          <div className="flex items-center justify-end gap-2">
                            <button
                              onClick={() => setSelectedUser(u)}
                              className="px-2.5 py-1.5 rounded-lg bg-slate-800 hover:bg-slate-700 text-slate-300 hover:text-white text-xs font-semibold border border-slate-700 transition"
                              title="Lihat Detail Profil Pengguna"
                            >
                              Detail
                            </button>

                            {u.email.toLowerCase() === 'albars2020@gmail.com' ? (
                              <span className="px-3 py-1.5 rounded-lg text-xs font-bold bg-[#F59E0B]/10 text-[#F59E0B] border border-[#F59E0B]/30 cursor-default">
                                👑 Owner
                              </span>
                            ) : (
                              <button
                                onClick={() => handleTogglePro(u.id, u.is_premium, u.email)}
                                className={`px-3 py-1.5 rounded-lg text-xs font-bold transition duration-150 ${
                                  u.is_premium
                                    ? 'bg-red-500/10 hover:bg-red-500/20 text-red-400 border border-red-500/30'
                                    : 'bg-[#F59E0B] hover:bg-[#D97706] text-[#0A1128] shadow-sm'
                                }`}
                              >
                                {u.is_premium ? 'Cabut PRO' : '👑 Jadikan PRO'}
                              </button>
                            )}
                          </div>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          </div>
        </section>
          </>
        ) : (
          <section className="space-y-6">
            <div className="rounded-2xl border border-blue-500/30 bg-gradient-to-br from-[#172554] to-[#0F1E3D] p-5 shadow-xl sm:p-7">
              <div className="mb-6 flex items-center gap-3">
                <div className="rounded-xl bg-blue-500/15 p-3 text-blue-300">
                  <Megaphone className="h-6 w-6" />
                </div>
                <div>
                  <h2 className="text-xl font-bold text-white">Buat Pengumuman Baru</h2>
                  <p className="text-sm text-slate-400">
                    Pengumuman aktif akan ditampilkan kepada pengguna BarFin.
                  </p>
                </div>
              </div>

              {announcementError && (
                <div
                  role="alert"
                  className="mb-5 rounded-xl border border-red-500/30 bg-red-500/10 px-4 py-3 text-sm text-red-300"
                >
                  {announcementError}
                </div>
              )}
              {announcementSuccess && (
                <div
                  role="status"
                  className="mb-5 rounded-xl border border-emerald-500/30 bg-emerald-500/10 px-4 py-3 text-sm text-emerald-300"
                >
                  {announcementSuccess}
                </div>
              )}

              <form onSubmit={handleCreateAnnouncement} className="space-y-4">
                <div className="grid gap-4 sm:grid-cols-2">
                  <label className="space-y-1.5 text-sm font-medium text-slate-300">
                    <span>Judul Pengumuman</span>
                    <input
                      required
                      maxLength={160}
                      value={announcementTitle}
                      onChange={(event) => setAnnouncementTitle(event.target.value)}
                      placeholder="Pembaruan Versi 7.12 Tersedia!"
                      className="w-full rounded-xl border border-slate-700 bg-[#0B132B] px-4 py-3 text-white placeholder-slate-500 outline-none focus:border-blue-400"
                    />
                  </label>
                  <label className="space-y-1.5 text-sm font-medium text-slate-300">
                    <span>Tipe Pengumuman</span>
                    <select
                      value={announcementType}
                      onChange={(event) =>
                        setAnnouncementType(event.target.value as AnnouncementType)
                      }
                      className="w-full rounded-xl border border-slate-700 bg-[#0B132B] px-4 py-3 text-white outline-none focus:border-blue-400"
                    >
                      <option value="update">🚀 Pembaruan Aplikasi</option>
                      <option value="maintenance">🛠️ Pemeliharaan Sistem</option>
                      <option value="bugfix">🐛 Perbaikan Bug</option>
                      <option value="info">📢 Informasi Umum</option>
                    </select>
                  </label>
                </div>

                <label className="block space-y-1.5 text-sm font-medium text-slate-300">
                  <span>Isi Pesan / Rincian</span>
                  <textarea
                    required
                    rows={5}
                    maxLength={5000}
                    value={announcementMessage}
                    onChange={(event) => setAnnouncementMessage(event.target.value)}
                    placeholder="Tuliskan informasi yang ingin disampaikan..."
                    className="w-full resize-y rounded-xl border border-slate-700 bg-[#0B132B] px-4 py-3 text-white placeholder-slate-500 outline-none focus:border-blue-400"
                  />
                </label>

                <div className="grid gap-4 sm:grid-cols-2">
                  <label className="space-y-1.5 text-sm font-medium text-slate-300">
                    <span>URL Tautan Aksi (opsional)</span>
                    <input
                      type="url"
                      value={announcementActionUrl}
                      onChange={(event) => setAnnouncementActionUrl(event.target.value)}
                      placeholder="https://..."
                      className="w-full rounded-xl border border-slate-700 bg-[#0B132B] px-4 py-3 text-white placeholder-slate-500 outline-none focus:border-blue-400"
                    />
                  </label>
                  <label className="space-y-1.5 text-sm font-medium text-slate-300">
                    <span>Label Tombol Aksi (opsional)</span>
                    <input
                      value={announcementActionLabel}
                      onChange={(event) => setAnnouncementActionLabel(event.target.value)}
                      placeholder={
                        announcementType === 'update'
                          ? 'Unduh Pembaruan'
                          : 'Buka Tautan'
                      }
                      className="w-full rounded-xl border border-slate-700 bg-[#0B132B] px-4 py-3 text-white placeholder-slate-500 outline-none focus:border-blue-400"
                    />
                  </label>
                </div>

                <button
                  type="button"
                  role="switch"
                  aria-checked={announcementIsActive}
                  onClick={() => setAnnouncementIsActive((active) => !active)}
                  className="flex w-fit items-center gap-3 rounded-xl border border-slate-700 bg-[#0B132B]/70 px-4 py-3 text-left"
                >
                  <span
                    className={`relative h-6 w-11 rounded-full transition ${
                      announcementIsActive ? 'bg-blue-500' : 'bg-slate-600'
                    }`}
                  >
                    <span
                      className={`absolute top-0.5 h-5 w-5 rounded-full bg-white shadow transition-transform ${
                        announcementIsActive ? 'translate-x-5' : 'translate-x-0.5'
                      }`}
                    />
                  </span>
                  <span className="text-sm font-medium text-slate-200">
                    Aktifkan Pengumuman
                  </span>
                </button>
                <button
                  type="submit"
                  disabled={isSavingAnnouncement}
                  className="flex w-full items-center justify-center gap-2 rounded-xl bg-blue-600 px-5 py-3 font-bold text-white shadow-lg transition hover:bg-blue-500 disabled:cursor-not-allowed disabled:opacity-60 sm:w-auto"
                >
                  <Megaphone className="h-4 w-4" />
                  {isSavingAnnouncement
                    ? 'Menyimpan...'
                    : 'Kirim / Publikasikan Pengumuman'}
                </button>
              </form>
            </div>

            <div className="overflow-hidden rounded-2xl border border-slate-800 bg-[#131E3A] shadow-xl">
              <div className="flex flex-wrap items-center justify-between gap-3 border-b border-slate-800 p-5">
                <div>
                  <h2 className="text-lg font-bold text-white">Riwayat Pengumuman</h2>
                  <p className="text-xs text-slate-400">
                    {announcements.length} pengumuman
                  </p>
                </div>
                <button
                  type="button"
                  onClick={loadAnnouncements}
                  disabled={isLoadingAnnouncements}
                  className="flex items-center gap-2 rounded-lg border border-slate-700 bg-slate-800 px-3 py-2 text-xs font-semibold text-slate-200 hover:bg-slate-700 disabled:opacity-50"
                >
                  <RefreshCw className={`h-4 w-4 ${isLoadingAnnouncements ? 'animate-spin' : ''}`} />
                  Perbarui
                </button>
              </div>
              {announcementError && (
                <div role="alert" className="border-b border-red-500/20 bg-red-500/10 px-5 py-3 text-sm text-red-300">
                  {announcementError}
                </div>
              )}
              <div className="overflow-x-auto">
                <table className="w-full min-w-[900px] text-left text-sm text-slate-300">
                  <thead className="bg-[#0B132B] text-xs uppercase tracking-wider text-slate-400">
                    <tr>
                      <th className="px-4 py-3">Tanggal</th>
                      <th className="px-4 py-3">Tipe</th>
                      <th className="px-4 py-3">Pengumuman</th>
                      <th className="px-4 py-3">Link Aksi</th>
                      <th className="px-4 py-3">Status</th>
                      <th className="px-4 py-3 text-right">Aksi</th>
                    </tr>
                  </thead>
                  <tbody className="divide-y divide-slate-800/60">
                    {isLoadingAnnouncements && announcements.length === 0 ? (
                      <tr><td colSpan={6} className="px-4 py-12 text-center text-slate-400">Memuat pengumuman...</td></tr>
                    ) : announcements.length === 0 ? (
                      <tr><td colSpan={6} className="px-4 py-12 text-center text-slate-400">Belum ada pengumuman.</td></tr>
                    ) : announcements.map((item) => {
                      const typeStyle: Record<AnnouncementType, string> = {
                        update: 'bg-blue-500/15 text-blue-300',
                        maintenance: 'bg-amber-500/15 text-amber-300',
                        bugfix: 'bg-emerald-500/15 text-emerald-300',
                        info: 'bg-violet-500/15 text-violet-300',
                      };
                      const typeLabel: Record<AnnouncementType, string> = {
                        update: '🚀 Update',
                        maintenance: '🛠️ Maintenance',
                        bugfix: '🐛 Bugfix',
                        info: '📢 Info',
                      };
                      return (
                        <tr key={item.id} className="align-top hover:bg-slate-800/20">
                          <td className="whitespace-nowrap px-4 py-4 text-xs text-slate-400">
                            {new Date(item.created_at).toLocaleString('id-ID')}
                          </td>
                          <td className="px-4 py-4">
                            <span className={`whitespace-nowrap rounded-full px-2.5 py-1 text-xs font-semibold ${typeStyle[item.type]}`}>
                              {typeLabel[item.type]}
                            </span>
                          </td>
                          <td className="max-w-sm px-4 py-4">
                            <p className="font-semibold text-white">{item.title}</p>
                            <p className="mt-1 whitespace-pre-wrap text-xs text-slate-400">{item.message}</p>
                          </td>
                          <td className="px-4 py-4">
                            {item.action_url ? (
                              <a href={item.action_url} target="_blank" rel="noreferrer" className="inline-flex max-w-[180px] items-center gap-1 truncate text-xs text-blue-300 hover:text-blue-200">
                                <ExternalLink className="h-3.5 w-3.5 shrink-0" />
                                {item.action_label || item.action_url}
                              </a>
                            ) : <span className="text-xs text-slate-500">—</span>}
                          </td>
                          <td className="px-4 py-4">
                            <span className={`rounded-full px-2.5 py-1 text-xs font-semibold ${item.is_active ? 'bg-emerald-500/15 text-emerald-300' : 'bg-slate-700 text-slate-300'}`}>
                              {item.is_active ? 'Aktif' : 'Nonaktif'}
                            </span>
                          </td>
                          <td className="px-4 py-4">
                            <div className="flex justify-end gap-2">
                              <button
                                type="button"
                                title={item.is_active ? 'Nonaktifkan' : 'Aktifkan'}
                                onClick={() => handleToggleAnnouncement(item)}
                                className={`rounded-lg border p-2 transition ${item.is_active ? 'border-amber-500/30 text-amber-300 hover:bg-amber-500/10' : 'border-emerald-500/30 text-emerald-300 hover:bg-emerald-500/10'}`}
                              >
                                <Power className="h-4 w-4" />
                              </button>
                              <button
                                type="button"
                                title="Hapus pengumuman"
                                onClick={() => handleDeleteAnnouncement(item)}
                                className="rounded-lg border border-red-500/30 p-2 text-red-300 transition hover:bg-red-500/10"
                              >
                                <Trash2 className="h-4 w-4" />
                              </button>
                            </div>
                          </td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
            </div>
          </section>
        )}
      </main>

      {/* User Profile Detail Modal */}
      {selectedUser && (
        <div className="fixed inset-0 z-50 bg-black/75 backdrop-blur-sm flex items-center justify-center p-4">
          <div className="w-full max-w-lg bg-[#101B38] border border-slate-700/80 rounded-3xl p-6 sm:p-7 shadow-2xl relative text-slate-200 animate-in fade-in zoom-in-95 duration-200">
            {/* Close Button */}
            <button
              onClick={() => setSelectedUser(null)}
              className="absolute top-5 right-5 p-2 text-slate-400 hover:text-white rounded-xl bg-slate-800/80 hover:bg-slate-700 transition"
              title="Tutup"
            >
              <X className="w-5 h-5" />
            </button>

            {/* Profile Header */}
            <div className="flex flex-col sm:flex-row items-center sm:items-start gap-5 pb-6 border-b border-slate-800">
              <div className="relative shrink-0">
                {selectedUser.avatar_url ? (
                  <Image
                    src={selectedUser.avatar_url}
                    alt={selectedUser.name}
                    width={80}
                    height={80}
                    unoptimized
                    className="w-20 h-20 rounded-2xl object-cover border-2 border-[#F59E0B] shadow-xl shadow-black/40"
                  />
                ) : (
                  <div className="w-20 h-20 rounded-2xl bg-gradient-to-tr from-blue-600 to-indigo-600 text-white flex items-center justify-center text-2xl font-bold uppercase border-2 border-slate-700 shadow-xl">
                    {selectedUser.name ? selectedUser.name.slice(0, 2) : 'BF'}
                  </div>
                )}
                {selectedUser.is_premium && (
                  <div className="absolute -bottom-1 -right-1 bg-[#F59E0B] p-1 rounded-full text-[#0A1128] shadow-md">
                    <Crown className="w-3.5 h-3.5" />
                  </div>
                )}
              </div>

              <div className="text-center sm:text-left min-w-0">
                <div className="flex flex-wrap items-center justify-center sm:justify-start gap-2">
                  <h3 className="text-xl font-bold text-white truncate max-w-[260px]">
                    {selectedUser.name}
                  </h3>
                  {selectedUser.email.toLowerCase() === 'albars2020@gmail.com' ? (
                    <span className="px-2.5 py-0.5 rounded-full text-xs font-bold bg-[#F59E0B]/20 text-[#F59E0B] border border-[#F59E0B]/40">
                      👑 OWNER
                    </span>
                  ) : selectedUser.is_premium ? (
                    <span className="px-2.5 py-0.5 rounded-full text-xs font-bold bg-[#F59E0B]/20 text-[#F59E0B] border border-[#F59E0B]/40 flex items-center gap-1">
                      <Crown className="w-3 h-3" /> PRO Member
                    </span>
                  ) : (
                    <span className="px-2.5 py-0.5 rounded-full text-xs font-semibold bg-slate-800 text-slate-400 border border-slate-700">
                      Free User
                    </span>
                  )}
                </div>
                <p className="text-sm text-slate-400 mt-1 break-all">{selectedUser.email}</p>
                {selectedUser.avatar_url && (
                  <a
                    href={selectedUser.avatar_url}
                    target="_blank"
                    rel="noreferrer"
                    className="inline-flex items-center gap-1 text-xs text-blue-400 hover:text-blue-300 mt-2 hover:underline"
                  >
                    <ExternalLink className="w-3.5 h-3.5" />
                    <span>Buka Foto Ukuran Penuh</span>
                  </a>
                )}
              </div>
            </div>

            {/* Details Grid */}
            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5 py-5 text-xs">
              <div className="bg-[#0B132B] p-3.5 rounded-xl border border-slate-800/80">
                <p className="text-slate-400 mb-1 flex items-center gap-1.5">
                  <Calendar className="w-3.5 h-3.5 text-blue-400" />
                  <span>Tanggal Mendaftar</span>
                </p>
                <p className="font-semibold text-white">
                  {new Date(selectedUser.created_at).toLocaleDateString('id-ID', {
                    day: 'numeric',
                    month: 'long',
                    year: 'numeric',
                    hour: '2-digit',
                    minute: '2-digit',
                  })}
                </p>
              </div>

              <div className="bg-[#0B132B] p-3.5 rounded-xl border border-slate-800/80">
                <p className="text-slate-400 mb-1 flex items-center gap-1.5">
                  <Clock className="w-3.5 h-3.5 text-emerald-400" />
                  <span>Terakhir Login</span>
                </p>
                <p className="font-semibold text-white">
                  {selectedUser.last_sign_in_at
                    ? new Date(selectedUser.last_sign_in_at).toLocaleDateString('id-ID', {
                        day: 'numeric',
                        month: 'short',
                        year: 'numeric',
                        hour: '2-digit',
                        minute: '2-digit',
                      })
                    : 'Belum pernah login'}
                </p>
              </div>

              <div className="bg-[#0B132B] p-3.5 rounded-xl border border-slate-800/80">
                <p className="text-slate-400 mb-1 flex items-center gap-1.5">
                  <ReceiptText className="w-3.5 h-3.5 text-indigo-400" />
                  <span>Aktivitas Transaksi</span>
                </p>
                <p className="font-semibold text-white">
                  {selectedUser.total_tx_count ?? 0} Transaksi dicatat
                </p>
              </div>

              <div className="bg-[#0B132B] p-3.5 rounded-xl border border-slate-800/80">
                <p className="text-slate-400 mb-1 flex items-center gap-1.5">
                  <Sparkles className="w-3.5 h-3.5 text-amber-400" />
                  <span>Kuota Ekspor Excel</span>
                </p>
                <div className="flex items-center justify-between">
                  <p className="font-semibold text-white">
                    {selectedUser.is_premium
                      ? '♾️ Unlimited'
                      : `${3 - (selectedUser.export_count || 0)}x sisa bulan ini`}
                  </p>
                  {!selectedUser.is_premium && (
                    <button
                      onClick={() => handleResetQuota(selectedUser.id)}
                      disabled={isResettingQuota}
                      className="px-2 py-1 rounded bg-blue-600 hover:bg-blue-500 text-white font-medium text-[10px] transition flex items-center gap-1"
                      title="Reset kuota menjadi 3x"
                    >
                      <RotateCcw className={`w-3 h-3 ${isResettingQuota ? 'animate-spin' : ''}`} />
                      <span>Reset</span>
                    </button>
                  )}
                </div>
              </div>
            </div>

            {/* User ID Copy Bar */}
            <div className="bg-[#0B132B] p-3 rounded-xl border border-slate-800 text-xs flex items-center justify-between mb-5">
              <span className="text-slate-400 truncate max-w-[280px]">
                UUID: <span className="text-slate-300 font-mono text-[11px]">{selectedUser.id}</span>
              </span>
              <button
                onClick={() => {
                  navigator.clipboard.writeText(selectedUser.id);
                  setCopiedUserId(true);
                  setTimeout(() => setCopiedUserId(false), 2000);
                }}
                className="text-xs text-blue-400 hover:text-blue-300 shrink-0 flex items-center gap-1 font-medium"
              >
                <Copy className="w-3.5 h-3.5" />
                <span>{copiedUserId ? 'Tersalin!' : 'Salin'}</span>
              </button>
            </div>

            {/* Action Buttons in Modal */}
            <div className="flex flex-col sm:flex-row items-center gap-3 pt-2">
              {selectedUser.email.toLowerCase() === 'albars2020@gmail.com' ? (
                <div className="w-full py-3 rounded-xl bg-slate-800 text-slate-400 font-bold text-center text-xs border border-slate-700">
                  🔒 Akun Owner Utama (Status PRO Permanen)
                </div>
              ) : (
                <>
                  <button
                    onClick={() =>
                      handleTogglePro(selectedUser.id, selectedUser.is_premium, selectedUser.email)
                    }
                    className={`w-full py-3 rounded-xl text-xs font-bold transition flex items-center justify-center gap-2 ${
                      selectedUser.is_premium
                        ? 'bg-red-500/15 hover:bg-red-500/25 text-red-400 border border-red-500/40'
                        : 'bg-[#F59E0B] hover:bg-[#D97706] text-[#0A1128] shadow-md shadow-[#F59E0B]/20'
                    }`}
                  >
                    <Crown className="w-4 h-4" />
                    <span>
                      {selectedUser.is_premium ? 'Cabut Lisensi PRO' : 'Aktifkan Menjadi Member PRO'}
                    </span>
                  </button>

                  <button
                    onClick={() => copyWaMessage(selectedUser.name)}
                    className="w-full sm:w-auto px-4 py-3 rounded-xl bg-emerald-600 hover:bg-emerald-500 text-white font-bold text-xs transition flex items-center justify-center gap-2 shrink-0"
                    title="Salin template balasan konfirmasi WhatsApp"
                  >
                    <CheckCircle2 className="w-4 h-4" />
                    <span>{copiedWa ? 'Tersalin!' : 'Salin Pesan WA'}</span>
                  </button>
                </>
              )}
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
