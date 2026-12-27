/**
 * Định dạng giá trị động trả từ Portal API (không khai báo cột cố định).
 *
 * Báo cáo / chứng từ có cột do SQL quyết định nên app giữ dữ liệu dạng
 * `[String: Any]` và định dạng tại chỗ khi hiển thị.
 */

import CoreFoundation
import Foundation

enum PortalValueFormat {
    /// true/false → "Có"/"Không".
    static func bool(_ value: Any?) -> String? {
        guard let value else { return nil }

        // JSONSerialization trả số 0/1 dưới dạng NSNumber; `as? Bool` của Swift
        // nhận nhầm chúng thành Bool. Phải xét NSNumber trước, chỉ nhận đúng
        // kiểu CFBoolean mới là cờ đúng/sai.
        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                return number.boolValue ? "Có" : "Không"
            }

            return nil
        }

        if let flag = value as? Bool {
            return flag ? "Có" : "Không"
        }

        return nil
    }

    /// Giá trị bất kỳ → chuỗi hiển thị; nil / NSNull → "—".
    static func text(_ value: Any?) -> String {
        guard let value else { return "—" }

        if value is NSNull {
            return "—"
        }

        // Xét NSNumber trước `as? Bool`: số 0/1 từ JSON là NSNumber, nếu xét
        // Bool trước thì mọi cột số có giá trị 0/1 sẽ hiện "Không"/"Có".
        if let number = value as? NSNumber {
            if CFGetTypeID(number) == CFBooleanGetTypeID() {
                return number.boolValue ? "Có" : "Không"
            }

            return NumberFormatter.localizedString(from: number, number: .decimal)
        }

        if let flag = value as? Bool {
            return flag ? "Có" : "Không"
        }

        if let text = value as? String {
            return text.isEmpty ? "—" : text
        }

        return String(describing: value)
    }

    /**
     * Giá trị thô dạng chuỗi — dùng cho mã/id đưa vào đường dẫn API.
     *
     * KHÔNG thêm dấu phân cách nghìn: `stt_rec = 1234` phải thành "1234",
     * không phải "1.234" (dấu chấm làm id sai → 404).
     */
    static func rawText(_ value: Any?) -> String {
        guard let value else { return "" }

        if value is NSNull {
            return ""
        }

        if let text = value as? String {
            return text
        }

        if let number = value as? NSNumber, CFGetTypeID(number) == CFBooleanGetTypeID() {
            return number.boolValue ? "true" : "false"
        }

        return String(describing: value)
    }

    /**
     * Hiển thị giá trị theo quy ước Portal: riêng `ksd` diễn giải theo
     * `docs/PROJECT_CONVENTIONS.md` §1 — 0 = đang sử dụng, 1 = bị khoá.
     */
    static func display(_ key: String, _ value: Any?) -> String {
        if key.lowercased() == "ksd", let number = value as? NSNumber,
            CFGetTypeID(number) != CFBooleanGetTypeID()
        {
            switch number.intValue {
            case 0: return "Đang sử dụng"
            case 1: return "Bị khoá"
            default: break
            }
        }

        return text(value)
    }

    /// Đọc field lồng nhau theo đường dẫn `a.b.c`.
    static func nested(_ object: [String: Any], path: String) -> Any? {
        var current: Any? = object

        for key in path.split(separator: ".") {
            if let dictionary = current as? [String: Any] {
                current = dictionary[String(key)]
            } else {
                return nil
            }
        }

        return current
    }

    /// Thứ tự field hiển thị: cột Portal khai báo trước, cột còn lại xếp sau.
    static func orderedKeys(of object: [String: Any], preferred: [String]) -> [String] {
        var keys = preferred.filter { object[$0] != nil }
        let known = Set(keys)

        for key in object.keys.sorted() where !known.contains(key) {
            keys.append(key)
        }

        return keys
    }
}
