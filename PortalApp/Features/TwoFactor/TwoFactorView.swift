/**
 * Màn hình xác thực hai yếu tố (2FA) — bước 2 của đăng nhập.
 *
 * Chỉ hiện khi `POST /api/v1/auth/token` trả `two_factor_required`.
 * Lúc đó mật khẩu ĐÃ đúng nhưng CHƯA có token — phải gửi mã 6 số (TOTP) hoặc
 * recovery code tới `POST /api/v1/auth/two-factor`.
 *
 * Quy tắc từ Portal (không tự chế):
 * - Challenge sống **5 phút**
 * - Sai **5 lần** → 429, phải đăng nhập lại
 * - Recovery code dùng **1 lần**
 */

import Combine
import SwiftUI

struct TwoFactorView: View {
    @EnvironmentObject private var session: SessionStore

    @State private var useRecovery = false
    @State private var code = ""
    @State private var recoveryCode = ""
    @State private var fieldError: String?
    @State private var remaining = 0
    @FocusState private var focused: Bool

    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                header

                if let challenge = session.twoFactorChallenge {
                    timerBanner(expiresAt: challenge.expiresAt)
                }

                if let error = session.error {
                    Text(error)
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.error)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Tokens.Spacing.md)
                        .background(Tokens.Color.error.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
                }

                if useRecovery {
                    recoveryField
                } else {
                    otpBlock
                }

                PrimaryButton(
                    label: "Xác thực",
                    loading: session.signingIn,
                    disabled: remaining <= 0
                ) {
                    Task { await handleSubmit() }
                }

                Button {
                    useRecovery.toggle()
                    fieldError = nil
                    session.error = nil
                } label: {
                    Text(
                        useRecovery
                            ? "Dùng mã 6 số thay thế"
                            : "Không có ứng dụng xác thực? Dùng mã dự phòng"
                    )
                    .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                    .foregroundColor(Tokens.Color.primary)
                }
                .buttonStyle(.plain)

                Button {
                    session.cancelTwoFactor()
                } label: {
                    Text("Quay lại đăng nhập")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }
                .buttonStyle(.plain)

                notice
            }
            .padding(Tokens.Spacing.xl)
        }
        .background(Tokens.Color.neutral)
        .scrollDismissesKeyboard(.interactively)
        .onAppear { updateRemaining() }
        .onReceive(timer) { _ in updateRemaining() }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text("Diepxuan")
                .font(.system(size: Tokens.FontSize.xs, weight: .semibold))
                .foregroundColor(Tokens.Color.secondary)
                .textCase(.uppercase)
                .tracking(1)

            Text("Xác thực hai yếu tố")
                .font(.system(size: Tokens.FontSize.xxl, weight: .semibold))
                .foregroundColor(Tokens.Color.onSurface)

            Text(
                useRecovery
                    ? "Nhập một mã dự phòng bạn đã lưu khi bật 2FA. Mỗi mã dùng được một lần."
                    : "Mở ứng dụng xác thực (Google Authenticator, Authy…) và nhập mã 6 số."
            )
            .font(.system(size: Tokens.FontSize.sm))
            .foregroundColor(Tokens.Color.secondary)
        }
    }

    /// Đồng hồ đếm ngược: challenge chỉ sống 5 phút.
    private func timerBanner(expiresAt: Date) -> some View {
        Text(
            remaining <= 0
                ? "Phiên xác thực đã hết hạn — đăng nhập lại."
                : "Còn \(formatRemaining(remaining)) để nhập mã"
        )
        .font(.system(size: Tokens.FontSize.sm))
        .foregroundColor(remaining <= 0 ? Tokens.Color.error : Tokens.Color.secondary)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Tokens.Spacing.md)
        .background(remaining <= 0 ? Tokens.Color.error.opacity(0.08) : Tokens.Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: Tokens.Radius.md)
                .stroke(Tokens.Color.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
    }

    private var otpBlock: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text("Mã xác thực")
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                .foregroundColor(Tokens.Color.onSurface)

            OtpInputView(value: $code, hasError: fieldError != nil || session.error != nil)
                .focused($focused)
                .onChange(of: code) { _, newValue in
                    // Nhập đủ 6 số là xác thực luôn — iOS autofill gõ cả 6 số
                    // trong một lần nên không cần bấm thêm.
                    if newValue.count == 6 {
                        Task { await handleSubmit() }
                    }
                }

            if let fieldError {
                Text(fieldError)
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.error)
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) {
                focused = true
            }
        }
    }

    private var recoveryField: some View {
        TextFieldView(
            label: "Mã dự phòng",
            text: $recoveryCode,
            errorText: fieldError,
            submitLabel: .go,
            onSubmit: { Task { await handleSubmit() } }
        )
    }

    private var notice: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text("Không nhận được mã?")
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                .foregroundColor(Tokens.Color.onSurface)

            Text(
                "Mã 6 số đổi mỗi 30 giây. Nếu điện thoại lệch giờ, mã sẽ sai — bật chế độ giờ tự động. Mã dự phòng chỉ dùng được một lần mỗi mã."
            )
            .font(.system(size: Tokens.FontSize.xs))
            .foregroundColor(Tokens.Color.secondary)
        }
        .padding(Tokens.Spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Tokens.Color.surface)
        .overlay(
            RoundedRectangle(cornerRadius: Tokens.Radius.md)
                .stroke(Tokens.Color.border, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
    }

    private func updateRemaining() {
        guard let challenge = session.twoFactorChallenge else {
            remaining = 0
            return
        }

        remaining = max(0, Int(ceil(challenge.expiresAt.timeIntervalSinceNow)))
    }

    private func formatRemaining(_ seconds: Int) -> String {
        let minutes = seconds / 60
        let rest = seconds % 60

        return "\(minutes):\(String(format: "%02d", rest))"
    }

    private func handleSubmit() async {
        session.error = nil

        if useRecovery {
            let value = recoveryCode.trimmingCharacters(in: .whitespaces)
            guard !value.isEmpty else {
                fieldError = "Vui lòng nhập mã dự phòng."
                return
            }
            fieldError = nil
            await session.submitTwoFactor(recoveryCode: value)
            return
        }

        let value = code.filter { $0.isNumber }
        guard !value.isEmpty else {
            fieldError = "Vui lòng nhập mã 6 số."
            return
        }
        // TOTP luôn 6 số. Chặn sớm để không tốn lượt thử của Portal.
        guard value.count == 6 else {
            fieldError = "Mã phải gồm đúng 6 chữ số."
            return
        }
        fieldError = nil
        await session.submitTwoFactor(code: value)
    }
}

/**
 * Ô nhập mã OTP 6 số — 6 ô vuông, căn giữa.
 *
 * KIẾN TRÚC: **một `TextField` trong suốt** phủ lên 6 ô chỉ để hiển thị.
 *
 * Vì sao không dùng 6 TextField riêng: iOS autofill gõ CẢ 6 số trong một lần
 * vào một field. Tách 6 field thì autofill chỉ điền ô đầu → phải nhập tay.
 */
struct OtpInputView: View {
    @Binding var value: String
    var length: Int = 6
    var hasError: Bool = false
    var editable: Bool = true

    var body: some View {
        ZStack {
            // TextField thật — trong suốt, phủ toàn bộ để bắt gõ + autofill.
            TextField("", text: $value)
                .keyboardType(.numberPad)
                .textContentType(.oneTimeCode)
                .foregroundColor(.clear)
                .tint(.clear)
                .accentColor(.clear)
                .disabled(!editable)
                .onChange(of: value) { _, newValue in
                    value = String(newValue.filter { $0.isNumber }.prefix(length))
                }

            HStack(spacing: Tokens.Spacing.sm) {
                ForEach(0..<length, id: \.self) { index in
                    cell(at: index)
                }
            }
            .allowsHitTesting(false)
        }
    }

    private func cell(at index: Int) -> some View {
        let digits = Array(value)
        let char = index < digits.count ? String(digits[index]) : ""

        return Text(char)
            .font(.system(size: Tokens.FontSize.lg, weight: .semibold))
            .foregroundColor(Tokens.Color.onSurface)
            .frame(width: 44, height: 52)
            .background(Tokens.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: Tokens.Radius.md)
                    .stroke(
                        hasError
                            ? Tokens.Color.error
                            : (char.isEmpty ? Tokens.Color.border : Tokens.Color.selectedBorder),
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
    }
}
