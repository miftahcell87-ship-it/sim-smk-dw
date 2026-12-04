import { NextRequest, NextResponse } from 'next/server';
import { authorize } from '@/lib/auth';
import { handleApiError } from '@/lib/api-response';
import { Role } from '@prisma/client';
import prisma from '@/lib/db';

const WA_ALLOWED_ROLES: Role[] = [
  Role.SUPER_ADMIN,
  Role.ADMIN_SEKOLAH,
  Role.KEPALA_SEKOLAH,
  Role.WAKA_KURIKULUM,
  Role.WAKA_KESISWAAN,
  Role.WAKA_HUMAS,
  Role.WAKA_SARPRAS,
  Role.BENDAHARA,
  Role.KTU,
  Role.OPERATOR,
  Role.GURU,
  Role.WALI_KELAS,
  Role.GURU_BK,
  Role.KOORDINATOR_BK,
  Role.KAPROG_TSM,
  Role.KAPROG_TKJ,
];

function normalizePhone(raw: string): string {
  const digits = raw.replace(/\D/g, '');
  if (digits.startsWith('0')) return `62${digits.slice(1)}`;
  return digits;
}

export async function POST(req: NextRequest) {
  try {
    const auth = authorize(req, WA_ALLOWED_ROLES);
    const body = await req.json();
    const { to, message, category, studentName, npsn } = body;

    if (!to || !message || typeof to !== 'string' || typeof message !== 'string') {
      return NextResponse.json(
        { error: 'Parameter "to" dan "message" wajib diisi berupa teks' },
        { status: 400 }
      );
    }

    const targetPhone = normalizePhone(to);
    if (targetPhone.length < 10 || targetPhone.length > 16) {
      return NextResponse.json(
        { error: 'Format nomor WhatsApp tujuan tidak valid' },
        { status: 400 }
      );
    }

    const provider = (process.env.WA_PROVIDER || '').toLowerCase().trim();
    const apiUrl = (process.env.WA_API_URL || '').trim();
    const apiToken = (process.env.WA_API_TOKEN || '').trim();

    let status = 'SIMULASI';
    let mode: 'LIVE' | 'SIMULATION' = 'SIMULATION';
    let providerLabel = 'Mode Simulasi (WA_PROVIDER / WA_API_TOKEN belum dikonfigurasi di .env)';
    let messageId = `WA-SIM-${Date.now()}`;

    if (provider === 'fonnte' && apiToken) {
      const endpoint = apiUrl || 'https://api.fonnte.com/send';
      const resp = await fetch(endpoint, {
        method: 'POST',
        headers: {
          Authorization: apiToken,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({ target: targetPhone, message }),
      });
      const result = await resp.json().catch(() => ({}));
      if (!resp.ok || result?.status === false) {
        return NextResponse.json(
          { success: false, error: `Fonnte gagal mengirim pesan: ${result?.reason || resp.statusText}` },
          { status: 502 }
        );
      }
      mode = 'LIVE';
      status = 'TERKIRIM';
      providerLabel = 'Fonnte WhatsApp API';
      messageId = String(result?.id?.[0] || `WA-FONNTE-${Date.now()}`);
    } else if (provider === 'waha' && apiUrl) {
      const headers: Record<string, string> = { 'Content-Type': 'application/json' };
      if (apiToken) headers['X-Api-Key'] = apiToken;
      const resp = await fetch(`${apiUrl.replace(/\/$/, '')}/api/sendText`, {
        method: 'POST',
        headers,
        body: JSON.stringify({
          session: process.env.WA_SESSION || 'default',
          chatId: `${targetPhone}@c.us`,
          text: message,
        }),
      });
      const result = await resp.json().catch(() => ({}));
      if (!resp.ok) {
        return NextResponse.json(
          { success: false, error: `WAHA gagal mengirim pesan: ${result?.message || resp.statusText}` },
          { status: 502 }
        );
      }
      mode = 'LIVE';
      status = 'TERKIRIM';
      providerLabel = 'WAHA Self-Hosted WhatsApp API';
      messageId = String(result?.id || `WA-WAHA-${Date.now()}`);
    }

    // Catat log pengiriman riil di LogActivity
    await prisma.logActivity.create({
      data: {
        tenantId: auth.tenantId,
        userId: auth.userId,
        action: mode === 'LIVE' ? 'WA_SEND' : 'WA_SIMULATE',
        module: 'WHATSAPP',
        detail: JSON.stringify({
          messageId,
          recipient: targetPhone,
          siswa: studentName || '-',
          kategori: category || 'UMUM',
          status,
          preview: message.length > 80 ? `${message.substring(0, 80)}...` : message,
        }),
      },
    }).catch(() => {});

    return NextResponse.json({
      success: true,
      mode,
      messageId,
      recipient: targetPhone,
      category: category || 'UMUM',
      studentName: studentName || '-',
      npsn: npsn || '20517748',
      status,
      sentAt: new Date().toISOString(),
      provider: providerLabel,
      preview: message.length > 60 ? `${message.substring(0, 60)}...` : message,
    });
  } catch (error) {
    return handleApiError(error);
  }
}

export async function GET(req: NextRequest) {
  try {
    const auth = authorize(req, WA_ALLOWED_ROLES);
    const provider = (process.env.WA_PROVIDER || '').toLowerCase().trim();
    const isConfigured = Boolean(
      (provider === 'fonnte' && process.env.WA_API_TOKEN) ||
      (provider === 'waha' && process.env.WA_API_URL)
    );

    const dbLogs = await prisma.logActivity.findMany({
      where: {
        tenantId: auth.tenantId || undefined,
        module: 'WHATSAPP',
      },
      orderBy: { createdAt: 'desc' },
      take: 30,
    });

    const logs = dbLogs.map((row) => {
      let parsed: Record<string, any> = {};
      try { parsed = JSON.parse(row.detail || '{}'); } catch {}
      return {
        id: parsed.messageId || row.id,
        recipient: parsed.recipient || '-',
        siswa: parsed.siswa || '-',
        kategori: parsed.kategori || 'UMUM',
        pesan: parsed.preview || row.detail || '-',
        status: parsed.status || row.action,
        waktu: row.createdAt.toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' }) + ' WIB',
      };
    });

    return NextResponse.json({
      gatewayStatus: isConfigured ? 'CONNECTED' : 'SIMULATION_MODE',
      mode: isConfigured ? 'LIVE' : 'SIMULATION',
      provider: isConfigured ? `${provider.toUpperCase()} WhatsApp API` : 'Belum Dikonfigurasi (Mode Simulasi)',
      notice: isConfigured
        ? 'Gateway WhatsApp aktif dan terhubung.'
        : 'Atur WA_PROVIDER (fonnte/waha), WA_API_URL, dan WA_API_TOKEN di .env untuk pengiriman pesan WhatsApp nyata.',
      logs,
    });
  } catch (error) {
    return handleApiError(error);
  }
}
