import { NextRequest } from 'next/server';
import { authorize } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import fs from 'fs';
import path from 'path';

const ALLOWED_EXTENSIONS = ['.jpg', '.jpeg', '.png', '.webp', '.pdf', '.doc', '.docx', '.xls', '.xlsx', '.csv'];
const MAX_FILE_SIZE_BYTES = 15 * 1024 * 1024; // 15 Megabytes

// POST /api/upload
export async function POST(request: NextRequest) {
  try {
    authorize(request);

    const contentType = request.headers.get('content-type') || '';
    const uploadsDir = path.join(process.cwd(), 'public', 'uploads');
    if (!fs.existsSync(uploadsDir)) {
      fs.mkdirSync(uploadsDir, { recursive: true });
    }

    // Handle multipart/form-data
    if (contentType.includes('multipart/form-data')) {
      const formData = await request.formData();
      const file = formData.get('file') as File | null;

      if (!file) {
        return errorResponse('File tidak ditemukan dalam request', 400);
      }

      if (file.size > MAX_FILE_SIZE_BYTES) {
        return errorResponse('Ukuran berkas melebihi batas maksimal 15 MB', 400);
      }

      const rawExt = path.extname(file.name).toLowerCase() || '.jpg';
      if (!ALLOWED_EXTENSIONS.includes(rawExt)) {
        return errorResponse(`Ekstensi berkas ${rawExt} tidak diizinkan. Mendukung: ${ALLOWED_EXTENSIONS.join(', ')}`, 400);
      }

      const bytes = await file.arrayBuffer();
      const buffer = Buffer.from(bytes);

      const safeBaseName = path.basename(file.name, rawExt).replace(/[^a-zA-Z0-9_-]/g, '_').substring(0, 30);
      const filename = `upload_${Date.now()}_${safeBaseName}${rawExt}`;
      const filePath = path.join(uploadsDir, filename);

      fs.writeFileSync(filePath, buffer);

      const fileUrl = `/uploads/${filename}`;
      return successResponse({
        filename,
        url: fileUrl,
        size: buffer.length,
      }, 'Berkas berhasil diunggah');
    }

    // Handle JSON base64
    if (contentType.includes('application/json')) {
      const body = await request.json();
      const { base64, filename: reqFilename } = body;

      if (!base64) {
        return errorResponse('Field base64 diperlukan', 400);
      }

      let dataBuffer: Buffer;
      let ext = '.jpg';

      if (base64.startsWith('data:image/')) {
        const matches = base64.match(/^data:image\/([a-zA-Z0-9]+);base64,(.+)$/);
        if (matches) {
          ext = `.${matches[1].toLowerCase()}`;
          dataBuffer = Buffer.from(matches[2], 'base64');
        } else {
          dataBuffer = Buffer.from(base64, 'base64');
        }
      } else if (base64.startsWith('data:application/pdf')) {
        ext = '.pdf';
        const cleanBase64 = base64.replace(/^data:application\/pdf;base64,/, '');
        dataBuffer = Buffer.from(cleanBase64, 'base64');
      } else if (base64.startsWith('data:')) {
        const cleanBase64 = base64.replace(/^data:.*?;base64,/, '');
        dataBuffer = Buffer.from(cleanBase64, 'base64');
      } else {
        dataBuffer = Buffer.from(base64, 'base64');
      }

      if (dataBuffer.length > MAX_FILE_SIZE_BYTES) {
        return errorResponse('Ukuran berkas melebihi batas maksimal 15 MB', 400);
      }

      // Sanitasi filename dari path traversal dan karakter berbahaya
      let finalExt = ext;
      let cleanName = `upload_${Date.now()}_${Math.random().toString(36).substring(2, 8)}`;

      if (reqFilename) {
        const parsed = path.parse(path.basename(reqFilename));
        if (parsed.ext) {
          finalExt = parsed.ext.toLowerCase();
        }
        cleanName = parsed.name.replace(/[^a-zA-Z0-9_-]/g, '_').substring(0, 30) + `_${Date.now()}`;
      }

      if (!ALLOWED_EXTENSIONS.includes(finalExt)) {
        return errorResponse(`Ekstensi berkas ${finalExt} tidak diizinkan. Mendukung: ${ALLOWED_EXTENSIONS.join(', ')}`, 400);
      }

      const filename = `${cleanName}${finalExt}`;
      const filePath = path.join(uploadsDir, filename);

      fs.writeFileSync(filePath, dataBuffer);

      const fileUrl = `/uploads/${filename}`;
      return successResponse({
        filename,
        url: fileUrl,
        size: dataBuffer.length,
      }, 'Berkas berhasil disimpan');
    }

    return errorResponse('Content-Type harus multipart/form-data atau application/json', 400);
  } catch (error) {
    return handleApiError(error);
  }
}
