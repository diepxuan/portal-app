/**
 * Design token — port từ /data/portal/docs/DESIGN.md (nguồn sự thật duy nhất).
 *
 * Mỗi giá trị dưới đây trích từ bảng Colors trong DESIGN.md, kèm tên Tailwind
 * tương ứng để đối chiếu. KHÔNG tự thêm màu mới ở đây: nếu cần màu chưa có,
 * phải hỏi Sếp và bổ sung vào DESIGN.md trước.
 */

import SwiftUI

enum Tokens {
    // MARK: - Colors

    enum Color {
        /// blue-600 — action chính, link quan trọng
        static let primary = SwiftUI.Color(hex: 0x2563EB)
        /// sky-500 — nhấn nhẹ
        static let tertiary = SwiftUI.Color(hex: 0x0EA5E9)
        /// gray-50 — nền trang mặc định
        static let neutral = SwiftUI.Color(hex: 0xF9FAFB)
        /// white — bề mặt card / form
        static let surface = SwiftUI.Color(hex: 0xFFFFFF)
        /// gray-800 — text chính
        static let onSurface = SwiftUI.Color(hex: 0x1F2937)
        /// gray-500 — text phụ, metadata
        static let secondary = SwiftUI.Color(hex: 0x6B7280)
        /// gray-200 — viền card, input, divider
        static let border = SwiftUI.Color(hex: 0xE5E7EB)
        /// red-600 — lỗi, hành động destructive
        static let error = SwiftUI.Color(hex: 0xDC2626)
        /// green-600 — badge hoàn thành
        static let success = SwiftUI.Color(hex: 0x16A34A)
        /// yellow-600 — cảnh báo
        static let warning = SwiftUI.Color(hex: 0xCA8A04)
        /// blue-50 — nền hàng/mục đang chọn
        static let selectedBg = SwiftUI.Color(hex: 0xEFF6FF)
        /// blue-100 — nền badge "Đang chọn"
        static let selectedBadgeBg = SwiftUI.Color(hex: 0xDBEAFE)
        /// blue-800 — chữ của badge đang chọn
        static let selectedText = SwiftUI.Color(hex: 0x1E40AF)
        /// blue-500 — viền ô đang chọn (focus ring của Portal)
        static let selectedBorder = SwiftUI.Color(hex: 0x3B82F6)
    }

    // MARK: - Typography

    enum FontSize {
        /// text-xs — caption, badge
        static let xs: CGFloat = 12
        /// text-sm — nội dung chính
        static let sm: CGFloat = 14
        /// text-lg — tiêu đề phụ
        static let lg: CGFloat = 18
        /// text-xl — tiêu đề card
        static let xl: CGFloat = 20
        /// text-2xl — tiêu đề trang
        static let xxl: CGFloat = 24
    }

    // MARK: - Spacing (grid 4px theo Tailwind — cấm giá trị lẻ)

    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
    }

    enum Radius {
        static let md: CGFloat = 8
        static let lg: CGFloat = 12
    }
}

extension Color {
    /// Tạo màu từ mã hex — `Color(hex: 0x2563EB)`.
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
