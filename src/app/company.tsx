/**
 * Màn hình chọn đơn vị (công ty).
 *
 * Hành vi bám Portal gốc:
 * - `diepxuan/laravel-catalog/src/Http/Livewire/System/CompanySelector.php`
 * - `diepxuan/laravel-catalog/resources/views/system/company-selector.blade.php`
 *
 * Nhãn tiếng Việt chép nguyên từ view gốc (qua `__()`):
 *   "Chọn đơn vị", "Mã", "Tên đơn vị", "Trạng thái", "Đang chọn", "Chọn",
 *   "Không có đơn vị được phân quyền."
 *
 * Khác biệt bắt buộc: Portal lưu lựa chọn vào session (server quyết định).
 * App lưu vào secure storage và gửi header `X-Company-Id` mỗi request
 * (xem src/api/context.ts). Không đổi hành vi hiển thị.
 */

import { router } from 'expo-router';
import { useState } from 'react';
import { Pressable, ScrollView, StyleSheet, Text, View } from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { BackButton } from '@/components/BackButton';
import { useAuth } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

export default function CompanyScreen() {
  const { companies, companyId, selectCompany } = useAuth();
  const [saving, setSaving] = useState<string | null>(null);

  async function handleSelect(maCty: string) {
    const company = companies.find((item) => item.ma_cty === maCty);
    if (!company || saving) {
      return;
    }

    setSaving(maCty);
    await selectCompany(company);
    setSaving(null);
    router.back();
  }

  return (
    <SafeAreaView style={styles.safe}>
      <ScrollView contentContainerStyle={styles.content}>
        <BackButton />

        <View style={styles.header}>
          <Text style={styles.title}>Chọn đơn vị</Text>
          <Text style={styles.subtitle}>Menu 90.40.17</Text>
        </View>

        {companies.length === 0 ? (
          <View style={styles.emptyCard}>
            <Text style={styles.emptyText}>Không có đơn vị được phân quyền.</Text>
          </View>
        ) : (
          <View style={styles.table}>
            <View style={styles.tableHead}>
              <Text style={[styles.th, styles.colCode]}>Mã</Text>
              <Text style={[styles.th, styles.colName]}>Tên đơn vị</Text>
              <Text style={[styles.th, styles.colStatus]}>Trạng thái</Text>
            </View>

            {companies.map((company) => {
              const isSelected = company.ma_cty === companyId;

              return (
                <Pressable
                  key={company.ma_cty}
                  accessibilityRole="button"
                  accessibilityState={{ selected: isSelected }}
                  disabled={isSelected || saving !== null}
                  onPress={() => handleSelect(company.ma_cty)}
                  style={({ pressed }) => [
                    styles.row,
                    isSelected && styles.rowSelected,
                    pressed && !isSelected && styles.rowPressed,
                  ]}
                >
                  <Text style={[styles.tdMono, styles.colCode]}>{company.ma_cty}</Text>
                  <Text style={[styles.td, styles.colName]} numberOfLines={2}>
                    {company.ten_cty}
                  </Text>

                  <View style={styles.colStatus}>
                    {isSelected ? (
                      <View style={styles.badge}>
                        <Text style={styles.badgeText}>Đang chọn</Text>
                      </View>
                    ) : (
                      <Text style={styles.actionText}>
                        {saving === company.ma_cty ? '…' : 'Chọn'}
                      </Text>
                    )}
                  </View>
                </Pressable>
              );
            })}
          </View>
        )}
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
  table: {
    backgroundColor: colors.surface,
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    overflow: 'hidden',
  },
  tableHead: {
    flexDirection: 'row',
    backgroundColor: colors.neutral,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.md,
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
    gap: spacing.sm,
  },
  th: {
    fontSize: fontSize.xs,
    fontWeight: fontWeight.medium,
    color: colors.secondary,
    textTransform: 'uppercase',
    letterSpacing: 0.5,
  },
  row: {
    flexDirection: 'row',
    alignItems: 'center',
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.md,
    borderBottomWidth: 1,
    borderBottomColor: colors.border,
    gap: spacing.sm,
  },
  rowSelected: {
    backgroundColor: colors.selectedBg,
  },
  rowPressed: {
    backgroundColor: colors.neutral,
  },
  colCode: {
    width: 64,
  },
  colName: {
    flex: 1,
  },
  colStatus: {
    width: 92,
    alignItems: 'flex-end',
  },
  td: {
    fontSize: fontSize.sm,
    color: colors.onSurface,
  },
  tdMono: {
    fontSize: fontSize.sm,
    color: colors.onSurface,
    fontFamily: 'monospace',
  },
  badge: {
    backgroundColor: colors.selectedBadgeBg,
    borderRadius: radius.md,
    paddingHorizontal: spacing.sm,
    paddingVertical: 3,
  },
  badgeText: {
    fontSize: fontSize.xs,
    fontWeight: fontWeight.medium,
    color: colors.selectedText,
  },
  actionText: {
    fontSize: fontSize.xs,
    fontWeight: fontWeight.medium,
    color: colors.primary,
  },
  emptyCard: {
    backgroundColor: colors.surface,
    borderRadius: radius.lg,
    borderWidth: 1,
    borderColor: colors.border,
    padding: spacing.xl,
    alignItems: 'center',
  },
  emptyText: {
    fontSize: fontSize.sm,
    color: colors.secondary,
    textAlign: 'center',
  },
});
