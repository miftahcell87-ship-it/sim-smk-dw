import { NextRequest } from 'next/server';
import { authorize } from '@/lib/auth';
import { issueDownloadTicket } from '@/lib/download-ticket';
import { successResponse, handleApiError } from '@/lib/api-response';

// POST /api/auth/download-ticket
// Mengeluarkan tiket unduhan sekali pakai (TTL 60 detik) untuk URL cetak PDF/Excel/Backup
export async function POST(request: NextRequest) {
  try {
    const auth = authorize(request);
    const { ticket, expiresInSeconds } = issueDownloadTicket(auth);
    return successResponse(
      { ticket, expiresInSeconds },
      'Tiket unduhan sekali pakai berhasil dibuat'
    );
  } catch (error) {
    return handleApiError(error);
  }
}

