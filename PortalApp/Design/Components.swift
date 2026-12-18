/**
 * Nút hành động chính — style theo token Portal.
 */

import SwiftUI

struct PrimaryButton: View {
    let label: String
    var loading: Bool = false
    var disabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button {
            action()
        } label: {
            ZStack {
                if loading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(label)
                        .font(.system(size: Tokens.FontSize.sm, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, Tokens.Spacing.md)
            .background(
                (disabled || loading)
                    ? Tokens.Color.primary.opacity(0.5) : Tokens.Color.primary
            )
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
        }
        .disabled(disabled || loading)
        .buttonStyle(.plain)
    }
}

/**
 * Ô nhập liệu dùng chung — style theo token Portal.
 */
struct TextFieldView: View {
    let label: String
    @Binding var text: String
    var errorText: String?
    var keyboard: UIKeyboardType = .default
    var autocapitalization: TextInputAutocapitalization = .never
    var submitLabel: SubmitLabel = .done
    var onSubmit: (() -> Void)?

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
            Text(label)
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                .foregroundColor(Tokens.Color.onSurface)

            TextField("", text: $text)
                .keyboardType(keyboard)
                .textInputAutocapitalization(autocapitalization)
                .autocorrectionDisabled()
                .submitLabel(submitLabel)
                .onSubmit { onSubmit?() }
                .padding(.horizontal, Tokens.Spacing.md)
                .padding(.vertical, Tokens.Spacing.sm)
                .background(Tokens.Color.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: Tokens.Radius.md)
                        .stroke(
                            errorText == nil ? Tokens.Color.border : Tokens.Color.error,
                            lineWidth: 1
                        )
                )

            if let errorText {
                Text(errorText)
                    .font(.system(size: Tokens.FontSize.xs))
                    .foregroundColor(Tokens.Color.error)
            }
        }
    }
}

/**
 * Nút quay lại — dùng ở đầu các màn con.
 */
struct BackButton: View {
    var label: String = "Quay lại"
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        Button {
            dismiss()
        } label: {
            HStack(spacing: Tokens.Spacing.xs) {
                Text("‹")
                    .font(.system(size: Tokens.FontSize.xl))
                Text(label)
                    .font(.system(size: Tokens.FontSize.sm, weight: .medium))
            }
            .foregroundColor(Tokens.Color.primary)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}
