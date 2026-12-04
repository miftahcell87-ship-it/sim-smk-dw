// Centralized Asia/Jakarta (WIB / UTC+7) date helpers to prevent UTC midnight rollover bugs in Docker containers

export function getWibDateString(date: Date = new Date()): string {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Jakarta',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(date);
}

/**
 * Returns a Date representing 00:00:00.000Z for today's WIB calendar date (YYYY-MM-DD).
 * Matches @db.Date columns stored in PostgreSQL.
 */
export function getWibTodayDate(): Date {
  const [y, m, d] = getWibDateString().split('-').map(Number);
  return new Date(Date.UTC(y, m - 1, d));
}

/**
 * Returns [startOfTodayUtc, startOfTomorrowUtc] for querying Date/DateTime columns for today in WIB.
 */
export function getWibTodayDateRange(): { start: Date; end: Date; dateStr: string } {
  const dateStr = getWibDateString();
  const [y, m, d] = dateStr.split('-').map(Number);
  const start = new Date(Date.UTC(y, m - 1, d));
  const end = new Date(Date.UTC(y, m - 1, d + 1));
  return { start, end, dateStr };
}

/**
 * Returns 00:00:00.000Z on the 1st of the current WIB month.
 */
export function getWibFirstDayOfMonth(): Date {
  const [y, m] = getWibDateString().split('-').map(Number);
  return new Date(Date.UTC(y, m - 1, 1));
}

/**
 * Normalizes a YYYY-MM-DD string (or current WIB date if omitted) to Date.UTC(y, m-1, d).
 */
export function parseWibDateOnly(dateStr?: string | null): Date {
  if (dateStr && /^\d{4}-\d{2}-\d{2}/.test(dateStr.trim())) {
    const [y, m, d] = dateStr.trim().substring(0, 10).split('-').map(Number);
    return new Date(Date.UTC(y, m - 1, d));
  }
  return getWibTodayDate();
}

