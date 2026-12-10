/**
 * Màn hình xác thực hai yếu tố (2FA) — bước 2 của đăng nhập.
 *
 * Chỉ hiện khi `POST /api/v1/auth/token` trả `two_factor_required`.
 * Lúc đó mật khẩu ĐÃ đúng nhưng CHƯA có token — phải gửi mã 6 số (TOTP) hoặc
 * recovery code tới `POST /api/v1/auth/two-factor`.
 *
 * Nguồn: `docs/api/AUTH.md` §2.2b + `TwoFactorController.php`.
 *
 * Quy tắc từ Portal (không tự chế):
 * - Challenge sống **5 phút** (`TwoFactorChallenge::TTL_MINUTES`)
 * - Sai **5 lần** → 429, phải đăng nhập lại
 * - Mã sai → 422 kèm "Còn N lần thử" — Portal đã trả tiếng Việt, hiện nguyên văn
 * - Recovery code dùng **1 lần**
 *
 * Bảo mật: mã và recovery code KHÔNG lưu xuống thiết bị, KHÔNG log.
 */

import { router } from 'expo-router';
import { useEffect, useRef, useState } from 'react';
import {
  KeyboardAvoidingView,
  Platform,
  Pressable,
  ScrollView,
  StyleSheet,
  Text,
  View,
  type TextInputInstance,
} from 'react-native';
import { SafeAreaView } from 'react-native-safe-area-context';

import { OtpInput } from '@/components/OtpInput';
import { PrimaryButton } from '@/components/PrimaryButton';
import { TextField } from '@/components/TextField';
import { useAuth } from '@/hooks/useAuth';
import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

/** Đếm ngược mỗi giây — hiển thị thời gian challenge còn hiệu lực. */
function useCountdown(expiresAtMs: number): number {
  // 0 = không có challenge. Trả 0 ngay, không đụng Date.now().
  const [remaining, setRemaining] = useState(0);

  useEffect(() => {
    if (expiresAtMs <= 0) {
      return;
    }

    const tick = () => {
      // Date.now() nằm trong effect/callback — không phải thân render.
      setRemaining(Math.max(0, Math.ceil((expiresAtMs - Date.now()) / 1000)));
    };

    tick();
    const timer = setInterval(tick, 1000);
    return () => clearInterval(timer);
  }, [expiresAtMs]);

  return remaining;
}

export default function TwoFactorScreen() {
  const {
    twoFactorChallenge,
    submitTwoFactor,
    cancelTwoFactor,
    signingIn,
    error,
    clearError,
    user,
  } = useAuth();

  const [useRecovery, setUseRecovery] = useState(false);
  const [code, setCode] = useState('');
  const [recoveryCode, setRecoveryCode] = useState('');
  const [fieldError, setFieldError] = useState<string | null>(null);
  const inputRef = useRef<TextInputInstance>(null);

  // Truyền 0 khi không có challenge — useCountdown tự trả 0, không gọi
  // Date.now() trong thân render (lint react-hooks/purity cấm hàm impure).
  const remaining = useCountdown(twoFactorChallenge?.expiresAtMs ?? 0);

  // Xác thực xong -> context có user + token, vào app.
  // Phải dùng effect vì `submitTwoFactor` set state bất đồng bộ.
  useEffect(() => {
    if (user) {
      router.replace('/');
    }
  }, [user]);

  // Mở màn là focus ô nhập — bớt một lần chạm.
  useEffect(() => {
    const timer = setTimeout(() => inputRef.current?.focus(), 250);
    return () => clearTimeout(timer);
  }, [useRecovery]);

  if (!twoFactorChallenge) {
    // Vào thẳng route này khi không có challenge (deep link, hoặc đã huỷ).
    return (
      <SafeAreaView style={styles.safe}>
        <View style={styles.centered}>
          <Text style={styles.centeredTitle}>Chưa có phiên xác thực</Text>
          <Text style={styles.centeredBody}>
            Vui lòng đăng nhập lại từ đầu để nhận mã xác thực.
          </Text>
          <PrimaryButton label="Về màn đăng nhập" onPress={cancelTwoFactor} />
        </View>
      </SafeAreaView>
    );
  }

  const expired = remaining <= 0;

  function formatRemaining(seconds: number): string {
    const m = Math.floor(seconds / 60);
    const s = seconds % 60;
    return `${m}:${String(s).padStart(2, '0')}`;
  }

  /**
   * @param codeOverride Mã truyền thẳng vào — dùng khi `OtpInput` gọi `onComplete`.
   *   Lý do: `onComplete` chạy NGAY sau `onChangeText`, state `code` chưa cập
   *   nhật (setState là async) → đọc `code` sẽ ra chuỗi cũ, thiếu 1 số.
   */
  async function handleSubmit(codeOverride?: string) {
    clearError();

    if (useRecovery) {
      const value = recoveryCode.trim();
      if (!value) {
        setFieldError('Vui lòng nhập mã dự phòng.');
        return;
      }
      setFieldError(null);
      await submitTwoFactor({ recoveryCode: value });
      return;
    }

    const value = (codeOverride ?? code).replace(/\s+/g, '');
    if (!value) {
      setFieldError('Vui lòng nhập mã 6 số.');
      return;
    }
    // TOTP luôn 6 số. Chặn sớm để không tốn lượt thử của Portal.
    if (!/^\d{6}$/.test(value)) {
      setFieldError('Mã phải gồm đúng 6 chữ số.');
      return;
    }
    setFieldError(null);
    await submitTwoFactor({ code: value });
  }

  return (
    <SafeAreaView style={styles.safe}>
      <KeyboardAvoidingView
        style={styles.flex}
        behavior={Platform.OS === 'ios' ? 'padding' : undefined}
      >
        <ScrollView
          contentContainerStyle={styles.content}
          keyboardShouldPersistTaps="handled"
        >
          <View style={styles.header}>
            <Text style={styles.eyebrow}>Diepxuan</Text>
            <Text style={styles.title}>Xác thực hai yếu tố</Text>
            <Text style={styles.subtitle}>
              {useRecovery
                ? 'Nhập một mã dự phòng bạn đã lưu khi bật 2FA. Mỗi mã dùng được một lần.'
                : 'Mở ứng dụng xác thực (Google Authenticator, Authy…) và nhập mã 6 số.'}
            </Text>
          </View>

          {/* Đồng hồ đếm ngược: challenge chỉ sống 5 phút. */}
          <View style={[styles.timer, expired && styles.timerExpired]}>
            <Text style={[styles.timerText, expired && styles.timerTextExpired]}>
              {expired
                ? 'Phiên xác thực đã hết hạn — đăng nhập lại.'
                : `Còn ${formatRemaining(remaining)} để nhập mã`}
            </Text>
          </View>

          {error ? (
            <View style={styles.banner} accessibilityRole="alert">
              <Text style={styles.bannerText}>{error}</Text>
            </View>
          ) : null}

          <View style={styles.form}>
            {useRecovery ? (
              <TextField
                ref={inputRef}
                label="Mã dự phòng"
                value={recoveryCode}
                onChangeText={(text) => {
                  setRecoveryCode(text);
                  if (fieldError) {
                    setFieldError(null);
                  }
                }}
                errorText={fieldError ?? undefined}
                placeholder="xxxxxxxxxx-xxxxxxxxxx"
                autoCapitalize="none"
                autoCorrect={false}
                returnKeyType="go"
                onSubmitEditing={() => handleSubmit()}
                editable={!signingIn && !expired}
              />
            ) : (
              <View style={styles.otpBlock}>
                <Text style={styles.otpLabel}>Mã xác thực</Text>

                <OtpInput
                  ref={inputRef}
                  value={code}
                  onChangeText={(text) => {
                    setCode(text);
                    if (fieldError) {
                      setFieldError(null);
                    }
                  }}
                  // Nhập đủ 6 số là xác thực luôn — iOS autofill gõ cả 6 số trong
                  // một lần nên không cần bấm thêm.
                  onComplete={(filled) => {
                    // Truyền `filled` thay vì để handleSubmit đọc state — state
                    // chưa kịp cập nhật tại thời điểm này.
                    void handleSubmit(filled);
                  }}
                  editable={!signingIn && !expired}
                  hasError={Boolean(fieldError) || Boolean(error)}
                />

                {fieldError ? <Text style={styles.otpError}>{fieldError}</Text> : null}
              </View>
            )}

            <PrimaryButton
              label="Xác thực"
              onPress={handleSubmit}
              loading={signingIn}
              disabled={expired}
            />

            <Pressable
              accessibilityRole="button"
              onPress={() => {
                setUseRecovery((prev) => !prev);
                setFieldError(null);
                clearError();
              }}
              style={({ pressed }) => [styles.switchLink, pressed && styles.switchPressed]}
            >
              <Text style={styles.switchText}>
                {useRecovery ? 'Dùng mã 6 số thay thế' : 'Không có ứng dụng xác thực? Dùng mã dự phòng'}
              </Text>
            </Pressable>

            <Pressable
              accessibilityRole="button"
              onPress={cancelTwoFactor}
              style={({ pressed }) => [styles.backLink, pressed && styles.switchPressed]}
            >
              <Text style={styles.backText}>Quay lại đăng nhập</Text>
            </Pressable>
          </View>

          <View style={styles.notice}>
            <Text style={styles.noticeTitle}>Không nhận được mã?</Text>
            <Text style={styles.noticeBody}>
              Mã 6 số đổi mỗi 30 giây. Nếu điện thoại lệch giờ, mã sẽ sai — bật
              chế độ giờ tự động. Mã dự phòng chỉ dùng được một lần mỗi mã.
            </Text>
          </View>
        </ScrollView>
      </KeyboardAvoidingView>
    </SafeAreaView>
  );
}

const styles = StyleSheet.create({
  safe: { flex: 1, backgroundColor: colors.neutral },
  flex: { flex: 1 },
  content: {
    padding: spacing.xl,
    gap: spacing.lg,
    flexGrow: 1,
    justifyContent: 'center',
  },
  header: { gap: spacing.xs },
  eyebrow: {
    fontSize: fontSize.xs,
    fontWeight: fontWeight.semibold,
    color: colors.secondary,
    letterSpacing: 1,
    textTransform: 'uppercase',
  },
  title: {
    fontSize: fontSize['2xl'],
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  subtitle: { fontSize: fontSize.sm, color: colors.secondary, lineHeight: 20 },
  timer: {
    backgroundColor: colors.surface,
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: radius.md,
    paddingHorizontal: spacing.md,
    paddingVertical: spacing.sm,
  },
  timerExpired: {
    backgroundColor: '#FEE2E2',
    borderColor: colors.error,
  },
  timerText: {
    fontSize: fontSize.sm,
    color: colors.secondary,
    textAlign: 'center',
  },
  timerTextExpired: {
    color: colors.error,
    fontWeight: fontWeight.medium,
  },
  banner: {
    backgroundColor: '#FEE2E2',
    borderWidth: 1,
    borderColor: colors.error,
    borderRadius: radius.md,
    padding: spacing.md,
  },
  bannerText: { fontSize: fontSize.sm, color: colors.error, lineHeight: 20 },
  form: { gap: spacing.md },
  // Khối OTP căn giữa toàn bộ
  otpBlock: { alignItems: 'center', gap: spacing.sm },
  otpLabel: {
    fontSize: fontSize.sm,
    fontWeight: fontWeight.medium,
    color: colors.onSurface,
  },
  otpError: {
    fontSize: fontSize.xs,
    color: colors.error,
    textAlign: 'center',
  },
  switchLink: { paddingVertical: spacing.sm, alignItems: 'center' },
  switchPressed: { opacity: 0.55 },
  switchText: {
    fontSize: fontSize.sm,
    color: colors.primary,
    fontWeight: fontWeight.medium,
    textAlign: 'center',
  },
  backLink: { paddingVertical: spacing.xs, alignItems: 'center' },
  backText: { fontSize: fontSize.sm, color: colors.secondary },
  notice: {
    backgroundColor: colors.surface,
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: radius.md,
    padding: spacing.md,
    gap: spacing.xs,
  },
  noticeTitle: {
    fontSize: fontSize.sm,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  noticeBody: { fontSize: fontSize.xs, color: colors.secondary, lineHeight: 18 },
  centered: {
    flex: 1,
    alignItems: 'center',
    justifyContent: 'center',
    gap: spacing.md,
    padding: spacing.xl,
  },
  centeredTitle: {
    fontSize: fontSize.lg,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
    textAlign: 'center',
  },
  centeredBody: {
    fontSize: fontSize.sm,
    color: colors.secondary,
    textAlign: 'center',
  },
});
