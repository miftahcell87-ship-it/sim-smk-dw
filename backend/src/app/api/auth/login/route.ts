import { NextRequest, NextResponse } from 'next/server';
import prisma from '@/lib/db';
import { comparePassword, generateAccessToken, generateRefreshToken } from '@/lib/auth';
import { successResponse, errorResponse, handleApiError } from '@/lib/api-response';
import { loginSchema, validateBody } from '@/lib/validators';
import { loginRateLimiter } from '@/lib/rate-limiter';
import { Role } from '@prisma/client';

// POST /api/auth/login
export async function POST(request: NextRequest) {
  try {
    const clientIp =
      request.headers.get('cf-connecting-ip')?.trim() ||
      request.headers.get('x-forwarded-for')?.split(',')[0].trim() ||
      request.headers.get('x-real-ip')?.trim() ||
      '127.0.0.1';

    const body = await request.json();
    const { username, password, tenantKode } = validateBody(loginSchema, body);

    // Kunci pelindung brute-force per IP & Username
    const rateLimitKey = `${clientIp}:${username.trim().toLowerCase()}`;
    const rateLimit = loginRateLimiter.check(rateLimitKey);

    if (rateLimit.isBlocked) {
      return NextResponse.json(
        {
          success: false,
          message: `Terlalu banyak percobaan login yang gagal. Akun/IP Anda dibatasi sementara. Silakan coba lagi dalam ${rateLimit.retryAfterSeconds} detik.`,
          retryAfter: rateLimit.retryAfterSeconds,
        },
        {
          status: 429,
          headers: {
            'Retry-After': String(rateLimit.retryAfterSeconds),
          },
        }
      );
    }

    let tenantId: string | null = null;
    let tenantInfo = null;

    if (tenantKode) {
      const tenant = await prisma.tenant.findUnique({
        where: { kode: tenantKode.toUpperCase().trim() },
      });

      if (!tenant) {
        return errorResponse('Sekolah dengan kode ini tidak ditemukan', 404);
      }

      if (!tenant.isActive) {
        return errorResponse('Akses sekolah dinonaktifkan', 403);
      }

      tenantId = tenant.id;
      tenantInfo = {
        id: tenant.id,
        kode: tenant.kode,
        nama: tenant.nama,
        logo: tenant.logo,
      };
    }

    // Cari user berdasarkan tenantId & username (mendukung input nama alias, email, maupun NIS/NISN)
    let user = null;
    const cleanUsername = username.trim().toLowerCase();

    const lookupCandidates = [
      username.trim(),
      cleanUsername,
      `${cleanUsername}.dw`,
      `${cleanUsername}.sas`,
    ];

    if (tenantId) {
      user = await prisma.user.findFirst({
        where: {
          tenantId,
          OR: [
            { username: { in: lookupCandidates } },
            { email: { equals: cleanUsername, mode: 'insensitive' } },
          ],
        },
        include: {
          tenant: true,
        },
      });

      // Cek apakah input berupa NIS / NISN siswa di tenant ini
      if (!user) {
        const siswa = await prisma.siswa.findFirst({
          where: {
            tenantId,
            OR: [
              { nis: cleanUsername },
              { nisn: cleanUsername },
              { nik: cleanUsername },
            ],
          },
          include: {
            user: {
              include: { tenant: true },
            },
          },
        });
        if (siswa?.user) {
          user = siswa.user;
        }
      }
    } else {
      // Coba cari SUPER_ADMIN terlebih dahulu
      user = await prisma.user.findFirst({
        where: {
          username: { in: lookupCandidates },
          role: Role.SUPER_ADMIN,
        },
        include: {
          tenant: true,
        },
      });

      // Jika belum ditemukan, cari secara global
      if (!user) {
        const users = await prisma.user.findMany({
          where: {
            OR: [
              { username: { in: lookupCandidates } },
              { email: { equals: cleanUsername, mode: 'insensitive' } },
            ],
          },
          include: { tenant: true },
        });

        if (users.length === 1) {
          user = users[0];
        } else if (users.length > 1) {
          // Prioritaskan akun sekolah aktif .dw
          user = users.find(u => u.username.endsWith('.dw')) || users[0];
        }
      }

      // Cek apakah input berupa NIS / NISN siswa global
      if (!user) {
        const siswa = await prisma.siswa.findFirst({
          where: {
            OR: [
              { nis: cleanUsername },
              { nisn: cleanUsername },
              { nik: cleanUsername },
            ],
          },
          include: {
            user: {
              include: { tenant: true },
            },
          },
        });
        if (siswa?.user) {
          user = siswa.user;
        }
      }
    }

    if (!user) {
      loginRateLimiter.increment(rateLimitKey);
      return errorResponse('Username atau password salah', 401);
    }

    if (!user.isActive) {
      return errorResponse('Akun Anda telah dinonaktifkan. Hubungi admin sekolah.', 403);
    }

    // Verifikasi password
    const isValid = await comparePassword(password, user.password);
    if (!isValid) {
      loginRateLimiter.increment(rateLimitKey);
      return errorResponse('Username atau password salah', 401);
    }

    // Reset rate limiter setelah login berhasil
    loginRateLimiter.reset(rateLimitKey);

    // Generate token JWT
    const payload = {
      userId: user.id,
      username: user.username,
      tenantId: user.tenantId,
      role: user.role,
      nama: user.nama,
    };

    const accessToken = generateAccessToken(payload);
    const refreshToken = generateRefreshToken(payload);

    // Simpan refreshToken dan update lastLogin
    await prisma.user.update({
      where: { id: user.id },
      data: {
        lastLogin: new Date(),
        refreshToken,
      },
    });

    // Catat log login
    await prisma.logActivity.create({
      data: {
        tenantId: user.tenantId,
        userId: user.id,
        action: 'LOGIN',
        module: 'AUTH',
        detail: `User ${user.username} (${user.role}) berhasil login`,
        ipAddress: clientIp,
      },
    });

    return successResponse({
      user: {
        id: user.id,
        username: user.username,
        nama: user.nama,
        email: user.email,
        avatar: user.avatar,
        role: user.role,
        tenant: user.tenant ? {
          id: user.tenant.id,
          kode: user.tenant.kode,
          nama: user.tenant.nama,
          logo: user.tenant.logo,
        } : tenantInfo,
      },
      accessToken,
      refreshToken,
    }, 'Login berhasil');

  } catch (error) {
    return handleApiError(error);
  }
}
