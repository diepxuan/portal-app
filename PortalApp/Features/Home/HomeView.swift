/**
 * Màn hình chính — dashboard + ngăn kéo menu.
 *
 * Dashboard CHỈ có 1 card: "Bảng điều khiển". Tên/email + Công ty/Năm + Đăng
 * xuất đã chuyển vào ngăn kéo (theo yêu cầu Sếp).
 *
 * Ngăn kéo mở bằng: vuốt từ mép trái, hoặc bấm nút menu ở góc trái.
 */

import SwiftUI

/// Mọi đích điều hướng từ menu/ngăn kéo trên `NavigationStack` của Home.
enum HomeDestination: Hashable {
    case dict(DictConfig)
    case portal(PortalScreenTarget)
}

struct HomeView: View {
    @EnvironmentObject private var session: SessionStore

    @State private var isDrawerOpen = false
    @State private var path: [HomeDestination] = []

    var body: some View {
        NavigationStack(path: $path) {
            ZStack(alignment: .leading) {
                VStack(spacing: 0) {
                    topBar
                    dashboard
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .background(Tokens.Color.neutral)

                // Lớp phủ tối khi ngăn kéo mở — bấm vào để đóng.
                if isDrawerOpen {
                    Color.black.opacity(0.45)
                        .ignoresSafeArea()
                        .onTapGesture { withAnimation { isDrawerOpen = false } }
                        .transition(.opacity)
                }

                // Ngăn kéo — trượt từ mép trái.
                GeometryReader { geometry in
                    if isDrawerOpen {
                        DrawerView(
                            onClose: { withAnimation { isDrawerOpen = false } },
                            onSelectDict: { config in
                                withAnimation { isDrawerOpen = false }
                                path.append(.dict(config))
                            },
                            onSelectPortal: { target in
                                withAnimation { isDrawerOpen = false }
                                path.append(.portal(target))
                            }
                        )
                        .frame(width: min(geometry.size.width * 0.86, 360))
                        .transition(.move(edge: .leading))
                        .zIndex(1)
                    }
                }
                .allowsHitTesting(isDrawerOpen)
            }
            .gesture(
                // Vuốt từ mép trái sang phải để mở ngăn kéo.
                DragGesture(minimumDistance: 20)
                    .onEnded { value in
                        if value.startLocation.x < 40, value.translation.width > 60 {
                            withAnimation { isDrawerOpen = true }
                        }
                    }
            )
            .navigationDestination(for: HomeDestination.self) { destination in
                switch destination {
                case .dict(let config):
                    DictListView(config: config)
                case .portal(let target):
                    PortalScreenView(target: target)
                }
            }
        }
        .tint(Tokens.Color.primary)
    }

    private var topBar: some View {
        HStack {
            Button {
                withAnimation { isDrawerOpen = true }
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.system(size: Tokens.FontSize.lg))
                    .foregroundColor(Tokens.Color.onSurface)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Mở menu")

            Spacer()
        }
        .padding(.horizontal, Tokens.Spacing.lg)
        .padding(.vertical, Tokens.Spacing.sm)
    }

    private var dashboard: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                // Dashboard: CHỈ card này. Không hiện số liệu giả.
                VStack(alignment: .leading, spacing: Tokens.Spacing.sm) {
                    Text("Bảng điều khiển")
                        .font(.system(size: Tokens.FontSize.xs, weight: .semibold))
                        .foregroundColor(Tokens.Color.secondary)
                        .textCase(.uppercase)
                        .tracking(0.5)

                    Text("Đây là trang dashboard — nơi hiển thị thông báo và số liệu tổng hợp.")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.onSurface)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("Hiện chưa có dữ liệu. Mở menu ở góc trái để vào các màn hình nghiệp vụ.")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.onSurface)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(Tokens.Spacing.lg)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Tokens.Color.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: Tokens.Radius.lg)
                        .stroke(Tokens.Color.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.lg))
            }
            .padding(Tokens.Spacing.xl)
        }
    }
}
