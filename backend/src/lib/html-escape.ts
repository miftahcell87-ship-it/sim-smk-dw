/**
 * Escapes HTML special characters to prevent Reflected/Stored XSS in server-rendered HTML/PDF print views.
 */
export function escapeHtml(input: unknown): string {
  if (input === null || input === undefined) return '';
  return String(input)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
}

/**
 * Sanitizes URLs for img src / CSS background url() to prevent javascript: or CSS injection.
 */
export function sanitizeUrl(input: unknown, fallback: string = ''): string {
  if (!input || typeof input !== 'string') return fallback;
  const trimmed = input.trim();
  if (
    trimmed.startsWith('/') ||
    trimmed.startsWith('https://') ||
    trimmed.startsWith('http://')
  ) {
    return trimmed.replace(/["'<>()\\]/g, '');
  }
  return fallback;
}

