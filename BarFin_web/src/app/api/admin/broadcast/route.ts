import { readFileSync } from 'node:fs';
import path from 'node:path';
import { cert, getApps, initializeApp, type ServiceAccount } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';
import { createClient } from '@supabase/supabase-js';

const adminEmail = 'albars2020@gmail.com';
const channelId = 'barfin_announcements';
const allowedTypes = new Set(['update', 'maintenance', 'bugfix', 'info']);

type BroadcastPayload = {
  title: string;
  message: string;
  type: string;
  action_url: string | null;
  action_label: string | null;
};

function getFirebaseApp() {
  const existingApp = getApps().find((app) => app.name === 'barfin-broadcast');
  if (existingApp) return existingApp;

  const credentialKey = process.env.FIREBASE_SERVICE_ACCOUNT_KEY;
  let serviceAccount: ServiceAccount;

  if (credentialKey && credentialKey.trim().length > 0) {
    try {
      serviceAccount = JSON.parse(credentialKey) as ServiceAccount;
    } catch (e) {
      throw new Error(
        `Gagal parse FIREBASE_SERVICE_ACCOUNT_KEY dari environment variable: ${e instanceof Error ? e.message : 'Invalid JSON'}`,
      );
    }
  } else {
    try {
      serviceAccount = JSON.parse(
        readFileSync(
          path.join(process.cwd(), 'firebase-service-account.json'),
          'utf8',
        ),
      ) as ServiceAccount;
    } catch {
      throw new Error(
        'FIREBASE_SERVICE_ACCOUNT_KEY tidak ditemukan di environment variable dan file lokal tidak tersedia.',
      );
    }
  }

  const rawAccount = serviceAccount as Record<string, string | undefined>;
  if (rawAccount.private_key) {
    rawAccount.private_key = rawAccount.private_key.replace(/\\n/g, '\n');
  }

  return initializeApp(
    { credential: cert(serviceAccount) },
    'barfin-broadcast',
  );
}

async function isAuthorizedAdmin(request: Request) {
  const authorization = request.headers.get('authorization');
  const accessToken = authorization?.match(/^Bearer\s+(.+)$/i)?.[1];
  if (!accessToken) return false;

  const supabaseUrl =
    process.env.NEXT_PUBLIC_SUPABASE_URL ||
    'https://ywmodspxtqpgdevdyzfm.supabase.co';
  const supabaseAnonKey =
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY ||
    'sb_publishable_8A3k0zMp0z2XqFvkhGd2Zw_Jl_bcmXN';
  const supabase = createClient(supabaseUrl, supabaseAnonKey, {
    auth: { persistSession: false, autoRefreshToken: false },
  });
  const { data, error } = await supabase.auth.getUser(accessToken);

  return !error && data.user?.email?.toLowerCase() === adminEmail;
}

function parsePayload(value: unknown): BroadcastPayload | null {
  if (!value || typeof value !== 'object') return null;
  const payload = value as Record<string, unknown>;
  if (
    typeof payload.title !== 'string' ||
    payload.title.trim().length === 0 ||
    payload.title.length > 160 ||
    typeof payload.message !== 'string' ||
    payload.message.trim().length === 0 ||
    payload.message.length > 5000 ||
    typeof payload.type !== 'string' ||
    !allowedTypes.has(payload.type)
  ) {
    return null;
  }

  const actionUrl = payload.action_url;
  const actionLabel = payload.action_label;
  if (
    (actionUrl !== null && typeof actionUrl !== 'string') ||
    (actionLabel !== null && typeof actionLabel !== 'string') ||
    (typeof actionUrl === 'string' && actionUrl.length > 2048) ||
    (typeof actionLabel === 'string' && actionLabel.length > 160)
  ) {
    return null;
  }
  if (typeof actionUrl === 'string') {
    try {
      const url = new URL(actionUrl);
      if (url.protocol !== 'https:' && url.protocol !== 'http:') return null;
    } catch {
      return null;
    }
  }

  return {
    title: payload.title.trim(),
    message: payload.message.trim(),
    type: payload.type,
    action_url: typeof actionUrl === 'string' ? actionUrl : null,
    action_label: typeof actionLabel === 'string' ? actionLabel : null,
  };
}

export async function POST(request: Request) {
  try {
    if (!(await isAuthorizedAdmin(request))) {
      return Response.json({ error: 'Akses admin diperlukan.' }, { status: 401 });
    }

    let requestBody: unknown;
    try {
      requestBody = await request.json();
    } catch {
      return Response.json(
        { error: 'Format JSON pengumuman tidak valid.' },
        { status: 400 },
      );
    }

    const payload = parsePayload(requestBody);
    if (!payload) {
      return Response.json(
        { error: 'Data pengumuman tidak valid.' },
        { status: 400 },
      );
    }

    const app = getFirebaseApp();
    const messageId = await getMessaging(app).send({
      topic: 'all_users',
      notification: {
        title: payload.title,
        body: payload.message,
      },
      data: {
        title: payload.title,
        message: payload.message,
        type: payload.type,
        action_url: payload.action_url ?? '',
        action_label: payload.action_label ?? '',
      },
      android: {
        priority: 'high',
        notification: {
          channelId,
          sound: 'default',
        },
      },
    });

    return Response.json({ success: true, messageId });
  } catch (error) {
    const errorMsg = error instanceof Error ? error.message : 'Unknown error';
    console.error('FCM broadcast failed:', errorMsg);
    return Response.json(
      { error: `Push gagal dikirim: ${errorMsg}` },
      { status: 500 },
    );
  }
}
