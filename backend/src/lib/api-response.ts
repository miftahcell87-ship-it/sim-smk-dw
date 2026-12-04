import { NextResponse } from 'next/server';
import { AuthError } from './auth';

// Standard API Response
export interface ApiResponse<T = unknown> {
  success: boolean;
  message: string;
  data?: T;
  meta?: {
    page?: number;
    limit?: number;
    total?: number;
    totalPages?: number;
  };
}

// Success response
export function successResponse<T>(data: T, message: string = 'Berhasil', status: number = 200): NextResponse {
  return NextResponse.json(
    {
      success: true,
      message,
      data,
    } satisfies ApiResponse<T>,
    { status }
  );
}

// Paginated success response
export function paginatedResponse<T>(
  data: T[],
  total: number,
  page: number,
  limit: number,
  message: string = 'Berhasil'
): NextResponse {
  return NextResponse.json(
    {
      success: true,
      message,
      data,
      meta: {
        page,
        limit,
        total,
        totalPages: Math.ceil(total / limit),
      },
    } satisfies ApiResponse<T[]>,
    { status: 200 }
  );
}

// Error response
export function errorResponse(message: string, status: number = 400): NextResponse {
  return NextResponse.json(
    {
      success: false,
      message,
    } satisfies ApiResponse,
    { status }
  );
}

// Handle errors in API routes
export function handleApiError(error: unknown): NextResponse {
  console.error('API Error:', error);

  if (error instanceof AuthError) {
    return errorResponse(error.message, error.statusCode);
  }

  if (error instanceof Error) {
    if (error.message.startsWith('Validasi gagal:') || error.name === 'ZodError') {
      return errorResponse(error.message, 400);
    }
    // Prisma errors
    if (error.message.includes('Unique constraint')) {
      return errorResponse('Data sudah ada (duplikat)', 409);
    }
    if (error.message.includes('Foreign key constraint')) {
      return errorResponse('Data terkait tidak ditemukan', 400);
    }
    if (error.message.includes('Record to update not found')) {
      return errorResponse('Data tidak ditemukan', 404);
    }

    const isProd = process.env.NODE_ENV === 'production';
    return errorResponse(isProd ? 'Terjadi kesalahan internal pada server' : error.message, 500);
  }

  return errorResponse('Terjadi kesalahan server', 500);
}

// Parse query params for pagination
export function parsePagination(searchParams: URLSearchParams): { page: number; limit: number; skip: number } {
  const page = Math.max(1, parseInt(searchParams.get('page') || '1'));
  const limit = Math.min(100, Math.max(1, parseInt(searchParams.get('limit') || '20')));
  const skip = (page - 1) * limit;
  return { page, limit, skip };
}

// Parse search query
export function parseSearch(searchParams: URLSearchParams): string | undefined {
  const q = searchParams.get('q') || searchParams.get('search');
  return q ? q.trim() : undefined;
}
