/**
 * Màn hình chọn năm làm việc.
 *
 * Hành vi bám Portal gốc:
 * - `diepxuan/laravel-catalog/src/Http/Livewire/Si/Vch/YearSelector.php`
 * - `diepxuan/laravel-catalog/resources/views/components/input-year-worked.blade.php`
 *   (`InputYearWorked::FIRST_YEAR = 2016`, `availableYears()` = 2016 → năm hiện tại + 1)
 *
 * Nhãn tiếng Việt chép nguyên từ view gốc:
 *   "Chọn năm làm việc", "Năm làm việc không hợp lệ."
 *
 * Quy tắc validate chép từ `YearSelector::selectYear()`:
 *   $year < FIRST_YEAR || $year > now()->year + 1  →  không hợp lệ
 * App không tự đặt quy tắc khác.
 */

import { router } from 'expo-router';
import { useMemo, useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { BackButton } from '@/components/BackButton';
import { useAuth } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

/** `InputYearWorked::FIRST_YEAR` — năm nhỏ nhất được chọn. */
const FIRST_YEAR = 2016;

/** `InputYearWorked::availableYears()` — 2016 → năm hiện tại + 1. */
function availableYears(currentYear: number): number[] {
  const years: number[] = [];
  for (let year = FIRST_YEAR; year <= currentYear + 1; year += 1) {
    years.push(year);
  }
  return years;
}

export default function YearScreen() {
  const { year, setYear } = useAuth();
  const [error, setError] = useState<string | null>(null);
  const [saving, setSaving] = useState<number | null>(null);

  const currentYear = new Date().getFullYear();
  const years = useMemo(() => availableYears(currentYear), [currentYear]);

  async function handleSelect(nextYear: number) {
    // Cùng quy tắc với YearSelector::selectYear()
    if (nextYear < FIRST_YEAR || nextYear > currentYear + 1) {
      setError('Năm làm việc không hợp lệ.');
      return;
    }

    setError(null);
    setSaving(nextYear);
    await setYear(nextYear);
    setSaving(null);
    router.back();
  }

  return (
    <SafeAreaView style={styles.safe}>
      <ScrollView contentContainerStyle={styles.content}>
        <BackButton />

        <View style={styles.header}>
          <Text style={styles.title}>Chọn năm làm việc</Text>
          <Text style={styles.subtitle}>SiChangeFY · menu 90.30.02</Text>
        </View>

        {error ? (
          <View style={styles.errorBanner}>
            <Text style={styles.errorText}>{error}</Text>
          </View>
        ) : null}

        <View style={styles.grid}>
          {years.map((item) => {
            const isSelected = item === year;

            return (
              <Pressable
                key={item}
                accessibilityRole="button"
                accessibilityState={{ selected: isSelected }}
                disabled={saving !== null}
                onPress={() => handleSelect(item)}
                style={({ pressed }) => [
                  styles.chip,
                  isSelected && styles.chipSelected,
                  pressed && !isSelected && styles.chipPressed,
                ]}
              >
                <Text style={[styles.chipText, isSelected && styles.chipTextSelected]}>
                  {saving === item ? '…' : item}
                </Text>
              </Pressable>
            );
          })}
        </View>
      </ScrollView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: {
    flex: 1,
    backgroundColor: colors.neutral,
  },
  content: {
    padding: spacing.lg,
    gap: spacing.lg,
  },
  header: {
    gap: spacing.xs,
  },
  title: {
    fontSize: fontSize.xl,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  subtitle: {
    fontSize: fontSize.sm,
    color: colors.secondary,
  },
  errorBanner: {
    backgroundColor: '#FEE2E2',
    borderWidth: 1,
    borderColor: colors.error,
    borderRadius: radius.md,
    padding: spacing.md,
  },
  errorText: {
    fontSize: fontSize.sm,
    color: colors.error,
  },
  // grid 2 cột trên mobile — Portal dùng grid-cols-2 cho màn hẹp
  grid: {
    flexDirection: 'row',
    flexWrap: 'wrap',
    gap: spacing.md,
  },
  chip: {
    flexBasis: '47%',
    flexGrow: 1,
    borderWidth: 1,
    borderColor: colors.border,
    backgroundColor: colors.surface,
    borderRadius: radius.md,
    paddingVertical: spacing.md,
    alignItems: 'center',
  },
  chipSelected: {
    borderColor: colors.selectedBorder,
    backgroundColor: colors.selectedBg,
  },
  chipPressed: {
    backgroundColor: colors.neutral,
  },
  chipText: {
    fontSize: fontSize.sm,
    fontWeight: fontWeight.medium,
    color: colors.onSurface,
  },
  chipTextSelected: {
    color: colors.selectedText,
  },
});
