/**
 * Màn hình đăng nhập.
 *
 * Hành vi bám Portal gốc (resources/views/auth/login.blade.php):
 * - Đăng nhập bằng **email** + password
 * - Lỗi validate hiển thị dưới field, lỗi chung hiển thị đầu form
 */

import SwiftUI

struct LoginView: View {
    @EnvironmentObject private var session: SessionStore

    @State private var email = ""
    @State private var password = ""
    @State private var emailError: String?
    @State private var passwordError: String?
    @FocusState private var focusedField: Field?

    private enum Field {
        case email
        case password
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                header

                if let error = session.error {
                    Text(error)
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.error)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Tokens.Spacing.md)
                        .background(Tokens.Color.error.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
                }

                TextFieldView(
                    label: "Email",
                    text: $email,
                    errorText: emailError,
                    keyboard: .emailAddress,
                    autocapitalization: .never,
                    submitLabel: .next,
                    onSubmit: { focusedField = .password }
                )
                .focused($focusedField, equals: .email)

                VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                    Text("Mật khẩu")
                        .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                        .foregroundColor(Tokens.Color.onSurface)

                    SecureField("", text: $password)
                        .textContentType(.password)
                        .focused($focusedField, equals: .password)
                        .submitLabel(.go)
                        .onSubmit { Task { await handleSubmit() } }
                        .padding(.horizontal, Tokens.Spacing.md)
                        .padding(.vertical, Tokens.Spacing.sm)
                        .background(Tokens.Color.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: Tokens.Radius.md)
                                .stroke(
                                    passwordError == nil ? Tokens.Color.border : Tokens.Color.error,
                                    lineWidth: 1
                                )
                        )

                    if let passwordError {
                        Text(passwordError)
                            .font(.system(size: Tokens.FontSize.xs))
                            .foregroundColor(Tokens.Color.error)
                    }
                }

                PrimaryButton(label: "Đăng nhập", loading: session.signingIn) {
                    Task { await handleSubmit() }
                }
            }
            .padding(Tokens.Spacing.xl)
        }
        .background(Tokens.Color.neutral)
        .scrollDismissesKeyboard(.interactively)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text("Diepxuan")
                .font(.system(size: Tokens.FontSize.xs, weight: .semibold))
                .foregroundColor(Tokens.Color.secondary)
                .textCase(.uppercase)
                .tracking(1)

            Text("Đăng nhập")
                .font(.system(size: Tokens.FontSize.xxl, weight: .semibold))
                .foregroundColor(Tokens.Color.onSurface)

            Text("Dùng tài khoản Portal để truy cập ứng dụng.")
                .font(.system(size: Tokens.FontSize.sm))
                .foregroundColor(Tokens.Color.secondary)
        }
    }

    /// Validate tối thiểu — Portal là nơi quyết định quy tắc thật.
    private func validate() -> Bool {
        var valid = true

        if email.trimmingCharacters(in: .whitespaces).isEmpty {
            emailError = "Vui lòng nhập email."
            valid = false
        } else if !email.contains("@") {
            emailError = "Email không hợp lệ."
            valid = false
        } else {
            emailError = nil
        }

        if password.isEmpty {
            passwordError = "Vui lòng nhập mật khẩu."
            valid = false
        } else {
            passwordError = nil
        }

        return valid
    }

    private func handleSubmit() async {
        session.error = nil
        guard validate() else { return }

        await session.signIn(email: email, password: password)
    }
}
