export const spacing = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
} as const;

// Minimum touch target size in dp (accessibility baseline).
export const minTouchTarget = 48;

export type SpacingToken = keyof typeof spacing;
