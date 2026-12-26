/**
 * Ngăn kéo menu — bố cục 4 phần theo yêu cầu Sếp:
 *   1. Ngữ cảnh (tên/email + Công ty/Năm)
 *   2. Lối vào 11 danh mục
 *   3. Cây menu (chiếm khoảng trống giữa)
 *   4. Nút Đăng xuất (cuối)
 *
 * BỎ tiêu đề "Menu" và nút "Đóng" — đóng bằng vuốt sang trái hoặc bấm ra ngoài.
 */

import SwiftUI

struct DrawerView: View {
    let onClose: () -> Void
    let onSelectDict: (DictConfig) -> Void
    let onSelectPortal: (PortalScreenTarget) -> Void

    @EnvironmentObject private var session: SessionStore

    var body: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
            contextBlock
                .padding(.horizontal, Tokens.Spacing.lg)

            // Lối vào 11 danh mục — SINH TỪ `dictConfigs`, không viết tay.
            ScrollView {
                VStack(spacing: Tokens.Spacing.xs) {
                    ForEach(dictConfigs) { config in
                        Button {
                            onClose()
                            onSelectDict(config)
                        } label: {
                            HStack {
                                Text(config.title)
                                    .font(.system(size: Tokens.FontSize.sm))
                                    .foregroundColor(Tokens.Color.onSurface)
                                    .lineLimit(1)
                                Spacer()
                                Text("›")
                                    .font(.system(size: Tokens.FontSize.lg))
                                    .foregroundColor(Tokens.Color.secondary)
                            }
                            .padding(.horizontal, Tokens.Spacing.lg)
                            .padding(.vertical, Tokens.Spacing.sm)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .frame(maxHeight: 220)

            Divider()

            // Cây menu — phần DUY NHẤT co giãn nên chiếm khoảng trống giữa.
            MenuTreeView(
                isDrawer: true,
                onSelectDict: onSelectDict,
                onSelectPortal: onSelectPortal
            )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

            Divider()

            PrimaryButton(label: "Đăng xuất") {
                Task { await session.signOut() }
            }
            .padding(.horizontal, Tokens.Spacing.lg)
            .padding(.bottom, Tokens.Spacing.md)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(Tokens.Color.surface)
    }

    private var contextBlock: some View {
        VStack(alignment: .leading, spacing: Tokens.Spacing.md) {
            if let user = session.user {
                VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                    Text(user.name)
                        .font(.system(size: Tokens.FontSize.xl, weight: .semibold))
                        .foregroundColor(Tokens.Color.onSurface)
                    Text(user.email)
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }
            }

            VStack(spacing: Tokens.Spacing.sm) {
                NavigationLink {
                    CompanyView()
                } label: {
                    contextRow(
                        label: "Công ty",
                        value: companyText
                    )
                }
                .buttonStyle(.plain)

                NavigationLink {
                    YearView()
                } label: {
                    contextRow(label: "Năm", value: String(session.year))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, Tokens.Spacing.md)
            .padding(.vertical, Tokens.Spacing.sm)
            .background(Tokens.Color.surface)
            .overlay(
                RoundedRectangle(cornerRadius: Tokens.Radius.lg)
                    .stroke(Tokens.Color.border, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.lg))
        }
    }

    private var companyText: String {
        guard let company = session.companies.first(where: { $0.maCty == session.companyId }) else {
            return "—"
        }

        return "\(company.tenCty) (\(company.maCty))"
    }

    private func contextRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: Tokens.FontSize.sm))
                .foregroundColor(Tokens.Color.secondary)
            Spacer()
            Text(value)
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                .foregroundColor(Tokens.Color.onSurface)
                .lineLimit(1)
            Text("›")
                .font(.system(size: Tokens.FontSize.lg))
                .foregroundColor(Tokens.Color.secondary)
        }
        .padding(.vertical, Tokens.Spacing.xs)
    }
}

/**
 * Màn hình chọn đơn vị (công ty).
 *
 * Nhãn tiếng Việt chép nguyên từ view gốc Portal:
 * "Chọn đơn vị", "Mã", "Tên đơn vị", "Trạng thái", "Đang chọn".
 */
struct CompanyView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var saving: String?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                BackButton()

                VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                    Text("Chọn đơn vị")
                        .font(.system(size: Tokens.FontSize.xl, weight: .semibold))
                        .foregroundColor(Tokens.Color.onSurface)
                    Text("Menu 90.40.17")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }

                if session.companies.isEmpty {
                    Text("Không có đơn vị được phân quyền.")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Tokens.Spacing.lg)
                        .background(Tokens.Color.surface)
                        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.lg))
                } else {
                    VStack(spacing: 0) {
                        ForEach(session.companies) { company in
                            companyRow(company)
                        }
                    }
                    .background(Tokens.Color.surface)
                    .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.lg))
                    .overlay(
                        RoundedRectangle(cornerRadius: Tokens.Radius.lg)
                            .stroke(Tokens.Color.border, lineWidth: 1)
                    )
                }
            }
            .padding(Tokens.Spacing.lg)
        }
        .background(Tokens.Color.neutral)
        .navigationBarBackButtonHidden(true)
    }

    private func companyRow(_ company: Company) -> some View {
        let isSelected = company.maCty == session.companyId

        return Button {
            guard !isSelected, saving == nil else { return }
            saving = company.maCty
            Task {
                await session.selectCompany(company)
                saving = nil
                dismiss()
            }
        } label: {
            HStack(spacing: Tokens.Spacing.md) {
                Text(company.maCty)
                    .font(.system(size: Tokens.FontSize.sm, design: .monospaced))
                    .foregroundColor(Tokens.Color.onSurface)
                    .frame(width: 64, alignment: .leading)

                Text(company.tenCty)
                    .font(.system(size: Tokens.FontSize.sm))
                    .foregroundColor(Tokens.Color.onSurface)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if isSelected {
                    Text("Đang chọn")
                        .font(.system(size: Tokens.FontSize.xs, weight: .medium))
                        .foregroundColor(Tokens.Color.selectedText)
                        .padding(.horizontal, Tokens.Spacing.sm)
                        .padding(.vertical, Tokens.Spacing.xs)
                        .background(Tokens.Color.selectedBadgeBg)
                        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
                } else if saving == company.maCty {
                    ProgressView()
                }
            }
            .padding(Tokens.Spacing.md)
            .background(isSelected ? Tokens.Color.selectedBg : Tokens.Color.surface)
        }
        .buttonStyle(.plain)
        .disabled(isSelected || saving != nil)
    }
}

/**
 * Màn hình chọn năm làm việc.
 *
 * Quy tắc validate chép từ `YearSelector::selectYear()`:
 *   $year < FIRST_YEAR || $year > now()->year + 1 → không hợp lệ
 */
struct YearView: View {
    @EnvironmentObject private var session: SessionStore
    @State private var error: String?
    @State private var saving: Int?
    @Environment(\.dismiss) private var dismiss

    /// `InputYearWorked::FIRST_YEAR` — năm nhỏ nhất được chọn.
    private let firstYear = 2016

    private var currentYear: Int {
        Calendar.current.component(.year, from: Date())
    }

    private var years: [Int] {
        Array(firstYear...(currentYear + 1))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Tokens.Spacing.lg) {
                BackButton()

                VStack(alignment: .leading, spacing: Tokens.Spacing.xs) {
                    Text("Chọn năm làm việc")
                        .font(.system(size: Tokens.FontSize.xl, weight: .semibold))
                        .foregroundColor(Tokens.Color.onSurface)
                    Text("SiChangeFY · menu 90.30.02")
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.secondary)
                }

                if let error {
                    Text(error)
                        .font(.system(size: Tokens.FontSize.sm))
                        .foregroundColor(Tokens.Color.error)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(Tokens.Spacing.md)
                        .background(Tokens.Color.error.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
                }

                LazyVGrid(columns: [GridItem(.adaptive(minimum: 80), spacing: Tokens.Spacing.sm)], spacing: Tokens.Spacing.sm) {
                    ForEach(years, id: \.self) { item in
                        yearChip(item)
                    }
                }
            }
            .padding(Tokens.Spacing.lg)
        }
        .background(Tokens.Color.neutral)
        .navigationBarBackButtonHidden(true)
    }

    private func yearChip(_ item: Int) -> some View {
        let isSelected = item == session.year

        return Button {
            handleSelect(item)
        } label: {
            Text(saving == item ? "…" : String(item))
                .font(.system(size: Tokens.FontSize.sm, weight: .medium))
                .foregroundColor(isSelected ? Tokens.Color.selectedText : Tokens.Color.onSurface)
                .frame(maxWidth: .infinity)
                .padding(.vertical, Tokens.Spacing.sm)
                .background(isSelected ? Tokens.Color.selectedBg : Tokens.Color.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: Tokens.Radius.md)
                        .stroke(
                            isSelected ? Tokens.Color.selectedBorder : Tokens.Color.border,
                            lineWidth: 1
                        )
                )
                .clipShape(RoundedRectangle(cornerRadius: Tokens.Radius.md))
        }
        .buttonStyle(.plain)
        .disabled(saving != nil)
    }

    private func handleSelect(_ nextYear: Int) {
        // Cùng quy tắc với YearSelector::selectYear()
        guard nextYear >= firstYear, nextYear <= currentYear + 1 else {
            error = "Năm làm việc không hợp lệ."
            return
        }

        error = nil
        saving = nextYear
        Task {
            await session.setYear(nextYear)
            saving = nil
            dismiss()
        }
    }
}
