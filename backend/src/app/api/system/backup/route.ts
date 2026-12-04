import { NextRequest, NextResponse } from 'next/server';
import fs from 'fs';
import path from 'path';
import zlib from 'zlib';
import { spawn } from 'child_process';
import { authorize } from '@/lib/auth';
import { Role } from '@prisma/client';
import { handleApiError } from '@/lib/api-response';

const MIN_VALID_GZIP_BYTES = 512;

function getBackupsDir(): string {
  const possiblePaths = [
    '/backups',
    path.join(process.cwd(), '..', 'backups'),
    path.join(process.cwd(), 'backups'),
  ];
  for (const p of possiblePaths) {
    if (fs.existsSync(p)) return p;
  }
  const defaultPath = path.join(process.cwd(), 'backups');
  if (!fs.existsSync(defaultPath)) {
    try {
      fs.mkdirSync(defaultPath, { recursive: true });
    } catch (_) {}
  }
  return defaultPath;
}

function formatSize(bytes: number): string {
  if (bytes >= 1024 * 1024) {
    return `${(bytes / (1024 * 1024)).toFixed(2)} MB`;
  }
  return `${(bytes / 1024).toFixed(1)} KB`;
}

function isValidBackupFile(filePath: string, size: number): boolean {
  if (size < MIN_VALID_GZIP_BYTES) return false;
  if (filePath.endsWith('.gz')) {
    try {
      const fd = fs.openSync(filePath, 'r');
      const header = Buffer.alloc(2);
      fs.readSync(fd, header, 0, 2, 0);
      fs.closeSync(fd);
      return header[0] === 0x1f && header[1] === 0x8b;
    } catch {
      return false;
    }
  }
  return true;
}

function parseDatabaseUrl(dbUrl: string) {
  const url = new URL(dbUrl);
  return {
    host: url.hostname,
    port: url.port || '5432',
    user: decodeURIComponent(url.username || 'postgres'),
    password: decodeURIComponent(url.password || ''),
    database: url.pathname.replace(/^\//, ''),
  };
}

async function runRealPgDumpGzip(dbUrl: string, outputFilePath: string): Promise<number> {
  const cfg = parseDatabaseUrl(dbUrl);
  const tmpPath = `${outputFilePath}.tmp`;

  return new Promise<number>((resolve, reject) => {
    const pgDump = spawn(
      'pg_dump',
      ['-h', cfg.host, '-p', cfg.port, '-U', cfg.user, '-d', cfg.database, '--no-owner', '--no-acl'],
      {
        env: { ...process.env, PGPASSWORD: cfg.password },
        stdio: ['ignore', 'pipe', 'pipe'],
      }
    );

    const gzip = zlib.createGzip({ level: 6 });
    const outStream = fs.createWriteStream(tmpPath);
    let stderrText = '';

    pgDump.stderr.on('data', (chunk) => {
      stderrText += chunk.toString();
    });

    pgDump.stdout.pipe(gzip).pipe(outStream);

    let pgExitCode: number | null = null;
    let streamFinished = false;

    const finalize = () => {
      if (pgExitCode === null || !streamFinished) return;
      if (pgExitCode !== 0) {
        try { fs.unlinkSync(tmpPath); } catch (_) {}
        return reject(new Error(`pg_dump gagal (exit ${pgExitCode}): ${stderrText.trim() || 'unknown error'}`));
      }
      try {
        const stat = fs.statSync(tmpPath);
        if (stat.size < MIN_VALID_GZIP_BYTES) {
          fs.unlinkSync(tmpPath);
          return reject(new Error(`Hasil backup terlalu kecil (${stat.size} bytes), dibatalkan.`));
        }
        fs.renameSync(tmpPath, outputFilePath);
        resolve(stat.size);
      } catch (err) {
        try { fs.unlinkSync(tmpPath); } catch (_) {}
        reject(err);
      }
    };

    pgDump.on('error', (err) => {
      try { fs.unlinkSync(tmpPath); } catch (_) {}
      reject(err);
    });
    outStream.on('error', (err) => {
      try { fs.unlinkSync(tmpPath); } catch (_) {}
      reject(err);
    });
    pgDump.on('close', (code) => {
      pgExitCode = code ?? 1;
      finalize();
    });
    outStream.on('finish', () => {
      streamFinished = true;
      finalize();
    });
  });
}

export async function GET(request: NextRequest) {
  try {
    authorize(request, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH, Role.KEPALA_SEKOLAH]);
    const { searchParams } = new URL(request.url);
    const downloadFile = searchParams.get('download');
    const backupsDir = getBackupsDir();

    if (downloadFile) {
      const safeFilename = path.basename(downloadFile);
      if (!safeFilename.endsWith('.sql.gz') && !safeFilename.endsWith('.sql')) {
        return NextResponse.json({ error: 'Format file backup tidak valid' }, { status: 400 });
      }
      const filePath = path.join(backupsDir, safeFilename);
      if (!fs.existsSync(filePath)) {
        return NextResponse.json({ error: 'File backup tidak ditemukan' }, { status: 404 });
      }

      const fileBuffer = fs.readFileSync(filePath);
      return new NextResponse(fileBuffer, {
        headers: {
          'Content-Type': safeFilename.endsWith('.gz') ? 'application/gzip' : 'application/sql',
          'Content-Disposition': `attachment; filename="${safeFilename}"`,
          'Content-Length': fileBuffer.length.toString(),
          'X-Content-Type-Options': 'nosniff',
        },
      });
    }

    let archives: any[] = [];
    if (fs.existsSync(backupsDir)) {
      const files = fs
        .readdirSync(backupsDir)
        .filter((f) => (f.endsWith('.sql.gz') || f.endsWith('.sql')) && !f.startsWith('.tmp_'))
        .sort((a, b) => {
          const statA = fs.statSync(path.join(backupsDir, a));
          const statB = fs.statSync(path.join(backupsDir, b));
          return statB.mtimeMs - statA.mtimeMs;
        });

      archives = files.map((f) => {
        const filePath = path.join(backupsDir, f);
        const stat = fs.statSync(filePath);
        const valid = isValidBackupFile(filePath, stat.size);

        return {
          id: `BCK-${path.parse(f).name}`,
          filename: f,
          size: formatSize(stat.size),
          rawBytes: stat.size,
          type: f.includes('instant') ? 'INSTANT_SNAPSHOT' : 'AUTOMATED_DAILY_BACKUP',
          isValid: valid,
          createdAt: stat.mtime.toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' }) + ' WIB',
          downloadUrl: `/api/system/backup?download=${encodeURIComponent(f)}`,
          status: valid ? 'TERVERIFIKASI AMAN' : 'KORUP / TIDAK VALID',
        };
      });
    }

    const validArchives = archives.filter((a) => a.isValid);

    return NextResponse.json({
      status: validArchives.length > 0 ? 'READY' : 'WARNING_NO_VALID_BACKUP',
      lastBackup: validArchives.length > 0 ? validArchives[0].createdAt : 'Belum ada backup valid',
      schedule: 'Setiap 24 Jam (Automated pg_dump Daemon)',
      cloudTarget: 'Pusat Data Mandiri SMKS Dharma Wanita Kromengan',
      totalArchives: archives.length,
      validArchivesCount: validArchives.length,
      archives,
    });
  } catch (error) {
    return handleApiError(error);
  }
}

export async function POST(req: NextRequest) {
  try {
    authorize(req, [Role.SUPER_ADMIN, Role.ADMIN_SEKOLAH]);
    const body = await req.json().catch(() => ({}));
    const action = body.action || 'CREATE_BACKUP';
    const backupsDir = getBackupsDir();

    if (action === 'CREATE_BACKUP') {
      const dbUrl = process.env.DATABASE_URL || '';
      if (!dbUrl) {
        return NextResponse.json({ success: false, error: 'DATABASE_URL tidak dikonfigurasi' }, { status: 500 });
      }

      const now = new Date();
      const formatter = new Intl.DateTimeFormat('en-CA', {
        timeZone: 'Asia/Jakarta',
        year: 'numeric',
        month: '2-digit',
        day: '2-digit',
        hour: '2-digit',
        minute: '2-digit',
        second: '2-digit',
        hour12: false,
      });
      const parts = Object.fromEntries(formatter.formatToParts(now).map((p) => [p.type, p.value]));
      const timestamp = `${parts.year}${parts.month}${parts.day}_${parts.hour}${parts.minute}${parts.second}`;
      const filename = `sim_smk_sas_backup_${timestamp}_instant.sql.gz`;
      const filePath = path.join(backupsDir, filename);

      const rawBytes = await runRealPgDumpGzip(dbUrl, filePath);

      return NextResponse.json({
        success: true,
        message: 'Snapshot Database PostgreSQL riil (pg_dump + gzip) berhasil dibuat dan diverifikasi.',
        archive: {
          id: `BCK-${timestamp}`,
          filename,
          size: formatSize(rawBytes),
          rawBytes,
          type: 'INSTANT_SNAPSHOT',
          isValid: true,
          createdAt: now.toLocaleString('id-ID', { timeZone: 'Asia/Jakarta' }) + ' WIB',
          downloadUrl: `/api/system/backup?download=${encodeURIComponent(filename)}`,
          status: 'TERVERIFIKASI AMAN',
        },
      });
    }

    if (action === 'RESTORE') {
      return NextResponse.json(
        {
          success: false,
          error:
            'Restore database langsung via HTTP dinonaktifkan demi keamanan integritas data produksi. Unduh arsip .sql.gz terverifikasi dan jalankan prosedur restore melalui CLI server: gunzip -c <file.sql.gz> | docker exec -i smksas_postgres psql -U postgres -d sim_smk_sas',
        },
        { status: 501 }
      );
    }

    return NextResponse.json({ error: 'Aksi tidak dikenal' }, { status: 400 });
  } catch (error) {
    return handleApiError(error);
  }
}
