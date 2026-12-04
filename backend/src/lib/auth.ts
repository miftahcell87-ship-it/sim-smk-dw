import jwt from 'jsonwebtoken';
import bcrypt from 'bcryptjs';
import { NextRequest } from 'next/server';
import { Role } from '@prisma/client';
import { consumeDownloadTicket } from './download-ticket';

function getRequiredSecret(envKey: 'JWT_SECRET' | 'JWT_REFRESH_SECRET', devFallback: string): string {
  const val = process.env[envKey];
  if (val && val.length >= 16) {
    return val;
  }
  if (process.env.NODE_ENV === 'production' && process.env.NEXT_PHASE !== 'phase-production-build') {
    throw new Error(`[SECURITY] Environment variable ${envKey} wajib diatur minimal 16 karakter di mode produksi!`);
  }
  return devFallback;
}

const JWT_SECRET = getRequiredSecret('JWT_SECRET', 'dev-only-jwt-secret-change-me');
const JWT_REFRESH_SECRET = getRequiredSecret('JWT_REFRESH_SECRET', 'dev-only-refresh-secret-change-me');

export interface JwtPayload {
  userId: string;
  username: string;
  tenantId: string | null;
  role: Role;
  nama: string;
}

// Hash password
export async function hashPassword(password: string): Promise<string> {
  return bcrypt.hash(password, 12);
}

// Compare password
export async function comparePassword(password: string, hash: string): Promise<boolean> {
  return bcrypt.compare(password, hash);
}

// Generate access token
export function generateAccessToken(payload: JwtPayload): string {
  return jwt.sign(payload, JWT_SECRET, {
    expiresIn: (process.env.JWT_EXPIRES_IN || '1d') as jwt.SignOptions['expiresIn'],
  });
}

// Generate refresh token
export function generateRefreshToken(payload: JwtPayload): string {
  return jwt.sign(payload, JWT_REFRESH_SECRET, {
    expiresIn: (process.env.JWT_REFRESH_EXPIRES_IN || '7d') as jwt.SignOptions['expiresIn'],
  });
}

// Verify access token
export function verifyAccessToken(token: string): JwtPayload | null {
  try {
    return jwt.verify(token, JWT_SECRET) as JwtPayload;
  } catch {
    return null;
  }
}

// Verify refresh token
export function verifyRefreshToken(token: string): JwtPayload | null {
  try {
    return jwt.verify(token, JWT_REFRESH_SECRET) as JwtPayload;
  } catch {
    return null;
  }
}

// Extract token from request header (or ?token= query param for authenticated GET downloads/PDF prints)
export function extractToken(request: NextRequest): string | null {
  const authHeader = request.headers.get('authorization');
  if (authHeader?.startsWith('Bearer ')) {
    return authHeader.substring(7);
  }
  if (request.method === 'GET') {
    const queryToken = request.nextUrl?.searchParams?.get('token');
    if (queryToken && queryToken.length > 20) {
      return queryToken;
    }
  }
  return null;
}

// Authenticate request - returns payload or null (supports Bearer JWT, ?ticket= one-time download ticket, or legacy ?token= on GET)
export function authenticateRequest(request: NextRequest): JwtPayload | null {
  if (request.method === 'GET') {
    const ticket = request.nextUrl?.searchParams?.get('ticket');
    if (ticket && ticket.length >= 32) {
      const payloadFromTicket = consumeDownloadTicket(ticket);
      if (payloadFromTicket) return payloadFromTicket;
    }
  }
  const token = extractToken(request);
  if (!token) return null;
  return verifyAccessToken(token);
}

// Check if user is Super Admin
export function isSuperAdmin(payload: JwtPayload): boolean {
  return payload.role === Role.SUPER_ADMIN;
}

// Check if user has required role
export function hasRole(payload: JwtPayload, allowedRoles: Role[]): boolean {
  if (isSuperAdmin(payload)) return true; // Super Admin has universal access
  return allowedRoles.includes(payload.role);
}

// Helper: Require Tenant Isolation (checks tenantId or Super Admin override)
export function getTenantId(payload: JwtPayload, requestTenantHeader?: string | null): string | null {
  if (isSuperAdmin(payload)) {
    return requestTenantHeader || payload.tenantId || null;
  }
  return payload.tenantId;
}

// Middleware helper: authenticate and authorize
export function authorize(request: NextRequest, allowedRoles?: Role[]): JwtPayload {
  const payload = authenticateRequest(request);
  
  if (!payload) {
    throw new AuthError('Token tidak valid atau sudah kedaluwarsa', 401);
  }

  if (allowedRoles && !hasRole(payload, allowedRoles)) {
    throw new AuthError('Anda tidak memiliki akses ke resource ini', 403);
  }

  return payload;
}

export class AuthError extends Error {
  statusCode: number;
  
  constructor(message: string, statusCode: number = 401) {
    super(message);
    this.statusCode = statusCode;
    this.name = 'AuthError';
  }
}
