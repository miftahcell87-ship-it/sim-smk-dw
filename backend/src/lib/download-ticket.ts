import crypto from 'crypto';
import type { JwtPayload } from './auth';

interface TicketEntry {
  payload: JwtPayload;
  expiresAt: number;
}

// In-memory store for short-lived (60s) single-use download tickets
// Avoids exposing long-lived JWTs in browser history, Referer headers, and Nginx access logs
const TICKET_TTL_MS = 60 * 1000;
const ticketStore = new Map<string, TicketEntry>();

function pruneExpired() {
  const now = Date.now();
  for (const [k, v] of ticketStore.entries()) {
    if (v.expiresAt <= now) {
      ticketStore.delete(k);
    }
  }
}

export function issueDownloadTicket(payload: JwtPayload): { ticket: string; expiresInSeconds: number } {
  pruneExpired();
  const ticket = crypto.randomBytes(24).toString('hex');
  ticketStore.set(ticket, {
    payload,
    expiresAt: Date.now() + TICKET_TTL_MS,
  });
  return { ticket, expiresInSeconds: Math.floor(TICKET_TTL_MS / 1000) };
}

export function consumeDownloadTicket(ticket: string): JwtPayload | null {
  const entry = ticketStore.get(ticket);
  if (!entry) return null;
  ticketStore.delete(ticket); // single-use
  if (entry.expiresAt <= Date.now()) return null;
  return entry.payload;
}

