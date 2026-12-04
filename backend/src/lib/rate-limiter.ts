// ============================================================
// SIM-SMK SAS — IN-MEMORY RATE LIMITER & BRUTE-FORCE DEFENSE
// SMKS Dharma Wanita Kromengan
// ============================================================

interface RateLimitRecord {
  count: number;
  firstAttempt: number;
  lastAttempt: number;
  blockedUntil?: number;
}

class RateLimiter {
  private store = new Map<string, RateLimitRecord>();
  private readonly defaultMaxAttempts: number;
  private readonly defaultWindowMs: number;
  private readonly defaultBlockDurationMs: number;

  constructor(
    maxAttempts = 5,
    windowMs = 5 * 60 * 1000, // 5 menit
    blockDurationMs = 5 * 60 * 1000 // blokir 5 menit jika melebihi batas
  ) {
    this.defaultMaxAttempts = maxAttempts;
    this.defaultWindowMs = windowMs;
    this.defaultBlockDurationMs = blockDurationMs;

    // Bersihkan entri lama setiap 10 menit
    if (typeof setInterval !== 'undefined') {
      setInterval(() => this.cleanup(), 10 * 60 * 1000);
    }
  }

  public check(
    key: string,
    maxAttempts = this.defaultMaxAttempts,
    windowMs = this.defaultWindowMs,
    blockDurationMs = this.defaultBlockDurationMs
  ): { isBlocked: boolean; remainingAttempts: number; retryAfterSeconds: number } {
    const now = Date.now();
    const record = this.store.get(key);

    if (!record) {
      return {
        isBlocked: false,
        remainingAttempts: maxAttempts,
        retryAfterSeconds: 0,
      };
    }

    // Jika sedang dalam masa blokir
    if (record.blockedUntil && record.blockedUntil > now) {
      const retryAfterSeconds = Math.ceil((record.blockedUntil - now) / 1000);
      return {
        isBlocked: true,
        remainingAttempts: 0,
        retryAfterSeconds,
      };
    }

    // Jika window waktu telah lewat, reset window
    if (now - record.firstAttempt > windowMs) {
      this.store.delete(key);
      return {
        isBlocked: false,
        remainingAttempts: maxAttempts,
        retryAfterSeconds: 0,
      };
    }

    // Cek apakah percobaan melebihi limit
    if (record.count >= maxAttempts) {
      record.blockedUntil = now + blockDurationMs;
      const retryAfterSeconds = Math.ceil(blockDurationMs / 1000);
      return {
        isBlocked: true,
        remainingAttempts: 0,
        retryAfterSeconds,
      };
    }

    return {
      isBlocked: false,
      remainingAttempts: maxAttempts - record.count,
      retryAfterSeconds: 0,
    };
  }

  public increment(key: string, windowMs = this.defaultWindowMs): void {
    const now = Date.now();
    const record = this.store.get(key);

    if (!record || now - record.firstAttempt > windowMs) {
      this.store.set(key, {
        count: 1,
        firstAttempt: now,
        lastAttempt: now,
      });
    } else {
      record.count += 1;
      record.lastAttempt = now;
    }
  }

  public reset(key: string): void {
    this.store.delete(key);
  }

  private cleanup(): void {
    const now = Date.now();
    for (const [key, record] of this.store.entries()) {
      if (now - record.lastAttempt > this.defaultWindowMs * 2 && (!record.blockedUntil || record.blockedUntil < now)) {
        this.store.delete(key);
      }
    }
  }
}

// Global instance untuk autentikasi login
export const loginRateLimiter = new RateLimiter(5, 5 * 60 * 1000, 5 * 60 * 1000);
