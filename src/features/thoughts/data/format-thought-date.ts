// Fixed to en-GB so the day comes before the month ("6 Dec") on every device.
const LOCALE = 'en-GB';

/** Short capture date for list rows, e.g. "6 Dec". */
export function formatShortDate(timestamp: number): string {
  return new Date(timestamp).toLocaleDateString(LOCALE, { day: 'numeric', month: 'short' });
}

/** Full capture date for the detail view, e.g. "6 December 2026". */
export function formatFullDate(timestamp: number): string {
  return new Date(timestamp).toLocaleDateString(LOCALE, {
    day: 'numeric',
    month: 'long',
    year: 'numeric',
  });
}
