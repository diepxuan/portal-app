/**
 * Điểm vào ứng dụng — rẽ nhánh theo trạng thái đăng nhập.
 *
 * Chưa đăng nhập → LoginView
 * Đang chờ xác thực 2FA → TwoFactorView
 * Đã đăng nhập → màn chính (dashboard + ngăn kéo)
 */

import SwiftUI

@main
struct PortalApp: App {
    @StateObject private var session = SessionStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(session)
        }
    }
}

struct RootView: View {
    @EnvironmentObject private var session: SessionStore

    var body: some View {
        Group {
            if session.restoring {
                VStack(spacing: Tokens.Spacing.md) {
                    ProgressView()
                    Text("Đang kiểm tra phiên đăng nhập…")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Tokens.Color.neutral)
            } else if !session.isSignedIn {
                if session.twoFactorChallenge != nil {
                    TwoFactorView()
                } else {
                    LoginView()
                }
            } else {
                HomeView()
            }
        }
        .preferredColorScheme(.light)
    }
}
