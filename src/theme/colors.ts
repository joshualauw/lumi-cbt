// Provisional matte green palette (light theme only). Final palette is still open.
export const colors = {
  primary: '#4F7355',
  primaryPressed: '#3F5E45',
  primarySoft: '#DCE6DC',
  background: '#F4F6F2',
  surface: '#FBFCFA',
  text: '#1F2A22',
  textMuted: '#5C6A5F',
  border: '#D5DDD4',
  onPrimary: '#FFFFFF',
  danger: '#A8432F',
} as const;

export type ColorToken = keyof typeof colors;
