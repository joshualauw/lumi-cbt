// System font; sizes in dp.
export const typography = {
  title: { fontSize: 24, fontWeight: '600', lineHeight: 32 },
  heading: { fontSize: 18, fontWeight: '600', lineHeight: 24 },
  body: { fontSize: 16, fontWeight: '400', lineHeight: 24 },
  caption: { fontSize: 13, fontWeight: '400', lineHeight: 18 },
} as const;

export type TypographyToken = keyof typeof typography;
