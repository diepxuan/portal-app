/**
 * Ô nhập mã OTP 6 số — hiển thị 6 ô vuông, căn giữa.
 *
 * KIẾN TRÚC: **một `TextInput` trong suốt** phủ lên 6 ô chỉ để hiển thị.
 *
 * Vì sao không dùng 6 `TextInput` riêng:
 * - iOS/Android autofill gõ **cả 6 số trong một lần** vào một field. Nếu tách
 *   6 field, autofill chỉ điền ô đầu, 5 ô sau rỗng → người dùng phải nhập tay.
 * - `oneTimeCode` / `sms-otp` chỉ hoạt động đúng khi là **một** field.
 * - Xoá lùi, dán mã, chọn tất cả — tất cả đều tự nhiên với 1 field.
 *
 * Cách làm này giống Google, Facebook, Shopee... trên iOS.
 *
 * Bàn phím: `number-pad` + `textContentType="oneTimeCode"`.
 * Nếu muốn iOS gợi ý mã từ SMS hoặc từ Passwords, phải có `textContentType`;
 * xem `docs/UI-STYLE.md` §6b để biết giới hạn của iOS với TOTP.
 */

import { useRef, useState } from 'react';
import { Pressable, StyleSheet, Text, TextInput, View, type TextInputInstance } from 'react-native';

import { colors, fontSize, fontWeight, radius, spacing } from '@/tokens';

interface OtpInputProps {
  /** Số chữ số — TOTP của Portal là 6 */
  length?: number;
  value: string;
  onChangeText: (value: string) => void;
  /** Gọi khi đã nhập đủ số và người dùng bấm "Xong" */
  onComplete?: (value: string) => void;
  editable?: boolean;
  /** Hiện viền đỏ khi mã sai */
  hasError?: boolean;
  ref?: React.Ref<TextInputInstance>;
}

export function OtpInput({
  length = 6,
  value,
  onChangeText,
  onComplete,
  editable = true,
  hasError = false,
  ref,
}: OtpInputProps) {
  const innerRef = useRef<TextInputInstance>(null);
  const [focused, setFocused] = useState(false);

  // Chỉ giữ chữ số — dán mã có khoảng trắng vẫn đúng.
  function handleChange(text: string) {
    const digits = text.replace(/\D/g, '').slice(0, length);
    onChangeText(digits);

    // Tự gọi onComplete khi đủ số: bớt một lần bấm, và iOS autofill gõ đủ 6 số
    // trong một lần nên có thể xác thực luôn.
    if (digits.length === length) {
      onComplete?.(digits);
    }
  }

  const cells = Array.from({ length }, (_, index) => value[index] ?? '');

  return (
    <Pressable
      accessibilityRole="none"
      onPress={() => innerRef.current?.focus()}
      style={styles.wrapper}
    >
      <View style={styles.row}>
        {cells.map((char, index) => {
          // Ô đang chờ nhập: ô đầu tiên còn trống khi đang focus.
          const isActive = focused && index === Math.min(value.length, length - 1);
          const filled = char !== '';

          return (
            <View
              key={index}
              style={[
                styles.cell,
                focused && !filled && styles.cellIdle,
                isActive && styles.cellActive,
                filled && styles.cellFilled,
                hasError && styles.cellError,
                !editable && styles.cellDisabled,
              ]}
            >
              <Text style={styles.cellText}>{char}</Text>
            </View>
          );
        })}
      </View>

      {/*
        Input THẬT nằm đè lên, trong suốt.
        - `opacity: 0` thay vì `display: none` — iOS không autofill cho field ẩn.
        - `fontSize: 1` để con trỏ không lộ ra ngoài ô.
        - `caretHidden` để không thấy nhấp nháy trên ô trong suốt.
      */}
      <TextInput
        ref={(node) => {
          innerRef.current = node;
          if (typeof ref === 'function') {
            ref(node);
          } else if (ref) {
            ref.current = node;
          }
        }}
        value={value}
        onChangeText={handleChange}
        onFocus={() => setFocused(true)}
        onBlur={() => setFocused(false)}
        keyboardType="number-pad"
        // `oneTimeCode` cho iOS gợi ý mã từ SMS và từ Passwords (nếu có).
        textContentType="oneTimeCode"
        autoComplete="one-time-code"
        maxLength={length}
        editable={editable}
        caretHidden
        style={styles.hiddenInput}
        accessibilityLabel="Mã xác thực 6 số"
      />
    </Pressable>
  );
}

// 46px: 6 ô × 46 + 5 gap × 8 = 316px, vừa cả iPhone SE (375px - 2×24 padding
// = 327px). Với 48px sẽ tràn 1px trên SE — đã tính và kiểm.
const CELL_SIZE = 46;
const CELL_GAP = spacing.sm;

const styles = StyleSheet.create({
  wrapper: {
    // `width: '100%'` là BẮT BUỘC: thiếu nó Pressable co theo nội dung, cụm ô
    // không có tham chiếu để căn giữa, và trên màn hẹp sẽ tràn phải.
    width: '100%',
    alignItems: 'center',
    justifyContent: 'center',
  },
  row: {
    flexDirection: 'row',
    justifyContent: 'center',
    alignItems: 'center',
    // `gap` thay vì margin: gọn hơn, không cộng dồn ở ô cuối.
    gap: CELL_GAP,
    // Cho phép co khi màn quá hẹp thay vì tràn ra ngoài.
    flexShrink: 1,
  },
  cell: {
    width: CELL_SIZE,
    // Vẫn giữ flexShrink: màn hẹp hơn SE (hiếm) thì ô co lại thay vì tràn.
    flexShrink: 1,
    height: CELL_SIZE + 8,
    borderWidth: 1,
    borderColor: colors.border,
    borderRadius: radius.md,
    backgroundColor: colors.surface,
    alignItems: 'center',
    justifyContent: 'center',
  },
  /** Ô còn trống, chưa focus */
  cellIdle: {
    borderColor: colors.border,
    backgroundColor: colors.surface,
  },
  /** Ô đang chờ nhập — viền xanh để biết gõ vào đâu */
  cellActive: {
    borderColor: colors.selectedBorder,
    borderWidth: 2,
  },
  /** Ô đã có số */
  cellFilled: {
    borderColor: colors.border,
    backgroundColor: colors.neutral,
  },
  cellError: {
    borderColor: colors.error,
  },
  cellDisabled: {
    opacity: 0.55,
  },
  cellText: {
    fontSize: fontSize.xl,
    fontWeight: fontWeight.semibold,
    color: colors.onSurface,
  },
  hiddenInput: {
    // Phủ kín cụm ô, trong suốt — để chạm vào đâu cũng focus được.
    position: 'absolute',
    top: 0,
    left: 0,
    right: 0,
    bottom: 0,
    opacity: 0,
    fontSize: 1,
    color: 'transparent',
  },
});
