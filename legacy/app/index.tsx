import { Text, View } from 'react-native';
import { palette, spacing, typography } from '@/theme/tokens';

export default function HomeScreen() {
  return (
    <View
      style={{
        flex: 1,
        backgroundColor: palette.dark.background,
        justifyContent: 'center',
        padding: spacing.lg,
      }}
    >
      <Text
        style={{
          color: palette.coral,
          fontSize: typography.caption,
          fontWeight: '800',
          letterSpacing: 2,
          marginBottom: spacing.sm,
        }}
      >
        АСТАНА
      </Text>
      <Text
        style={{
          color: palette.dark.text,
          fontSize: typography.title,
          fontWeight: '900',
        }}
      >
        CityPulse
      </Text>
    </View>
  );
}
