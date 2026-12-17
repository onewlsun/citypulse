export const palette = {
  dark: {
    background: '#0F0E17',
    surface: '#191825',
    surfaceElevated: '#242236',
    text: '#F7F6FB',
    textMuted: '#A9A7B8',
    border: '#353348',
  },
  light: {
    background: '#F4F1EA',
    surface: '#FFFDF8',
    surfaceElevated: '#FFFFFF',
    text: '#17151F',
    textMuted: '#696676',
    border: '#DAD5C8',
  },
  coral: '#FF5C5C',
  lime: '#C8F560',
  success: '#79D79A',
  warning: '#F5C451',
} as const;

export const spacing = {
  xs: 4,
  sm: 8,
  md: 16,
  lg: 24,
  xl: 32,
  xxl: 48,
} as const;

export const radius = {
  sm: 8,
  md: 12,
  lg: 18,
  pill: 999,
} as const;

export const typography = {
  title: 32,
  heading: 24,
  subheading: 18,
  body: 16,
  caption: 13,
} as const;
