// Copyright (C) 2026 18c11003 and NhipKey contributors
// SPDX-License-Identifier: GPL-3.0-only

import Foundation

/// Local corrections for known spellings. A valid isolated word such as
/// "sữa", "hổ", "nghỉ" or "nghĩ" must not be changed without context.
enum ToneSpelling {
    private static let common = [
        "trãi": "trải", "lổi": "lỗi", "xãy": "xảy", "xữ": "xử", "sẳn": "sẵn", "khã": "khả",
        "hưỡng": "hưởng", "bỡi": "bởi", "mổi": "mỗi", "đễ": "để", "vửng": "vững", "nhửng": "những",
        "chổ": "chỗ", "gữi": "gửi", "giử": "giữ", "hửu": "hữu", "thữ": "thử", "chuẫn": "chuẩn",
        "miển": "miễn", "kễ": "kể", "tuỗi": "tuổi", "tưỡng": "tưởng", "nghỉa": "nghĩa", "dưởng": "dưỡng",
        "trể": "trễ", "ngẩu": "ngẫu", "khẫu": "khẩu", "trỡ": "trở", "chẵng": "chẳng",
        "thoãi": "thoải"
    ]

    // A preceding word limits which second-word substitutions are allowed.
    private static let after: [String: [String: String]] = [
        "chia": ["sẽ": "sẻ"], "san": ["sẽ": "sẻ"], "suy": ["nghỉ": "nghĩ"], "ý": ["nghỉ": "nghĩ"],
        "kỳ": ["nghĩ": "nghỉ"], "nghỉ": ["lể": "lễ"], "lịch": ["sữ": "sử"], "thực": ["tiển": "tiễn"],
        "phát": ["triễn": "triển"], "hướng": ["dẩn": "dẫn"], "hấp": ["dẩn": "dẫn"], "rực": ["rở": "rỡ"],
        "gọn": ["ghẻ": "ghẽ"], "mạnh": ["mẻ": "mẽ"], "vui": ["vẽ": "vẻ"], "vất": ["vã": "vả"],
        "cảm": ["nghỉ": "nghĩ"], "dễ": ["dải": "dãi"], "chỉnh": ["sữa": "sửa"], "văn": ["bãn": "bản"],
        "cơ": ["bãn": "bản"], "phiên": ["bãn": "bản"], "sản": ["phẫm": "phẩm"],
        "giải": ["thưỡng": "thưởng"], "tài": ["khoãn": "khoản"], "thỉnh": ["thoãng": "thoảng"],
        "hoàn": ["hão": "hảo", "chĩnh": "chỉnh"], "chính": ["tã": "tả", "sác": "xác"],
        "ngôn": ["ngử": "ngữ"], "mật": ["khẫu": "khẩu"], "bảo": ["mậc": "mật"], "bổ": ["xung": "sung"],
        "sai": ["xót": "sót"], "thiếu": ["xót": "sót"], "xuất": ["xắc": "sắc"], "sắp": ["sếp": "xếp"],
        "chăm": ["chĩ": "chỉ"], "cẩn": ["thậng": "thận"], "kết": ["quã": "quả"], "đơn": ["giãn": "giản"],
        "hình": ["ãnh": "ảnh"], "sạch": ["sẻ": "sẽ"], "chẩn": ["đoáng": "đoán"], "xinh": ["sắn": "xắn"],
        "tất": ["cã": "cả"], "bắt": ["buột": "buộc"], "trì": ["hoản": "hoãn"], "đề": ["suất": "xuất"],
        "bền": ["bĩ": "bỉ"], "xem": ["sét": "xét"], "câu": ["hõi": "hỏi"], "giúp": ["đở": "đỡ"],
        "sẵn": ["sàn": "sàng"], "kế": ["hoặt": "hoạch"],
        "trách": ["nhiêm": "nhiệm"], "kinh": ["nghiêm": "nghiệm"], "trường": ["hơp": "hợp"],
        "dữ": ["liêu": "liệu"], "điều": ["kiên": "kiện"],
        "kiên": ["nhẩn": "nhẫn"], "khán": ["giã": "giả"],
        "tác": ["giã": "giả"], "độc": ["giã": "giả"],
        "rảnh": ["rổi": "rỗi"], "tranh": ["cải": "cãi"],
        "học": ["hõi": "hỏi"], "mẫu": ["mả": "mã"]
    ]

    // First-word edits are possible only in a verified adjacent pair.
    private static let before: [String: [String: String]] = [
        "sữa": ["lỗi": "sửa", "lổi": "sửa", "chữa": "sửa", "đổi": "sửa"], "hổ": ["trợ": "hỗ"],
        "nghĩ": ["ngơi": "nghỉ", "phép": "nghỉ", "hưu": "nghỉ"], "nghỉ": ["rằng": "nghĩ"],
        "kỷ": ["thuật": "kỹ", "năng": "kỹ", "sư": "kỹ"], "kỹ": ["niệm": "kỷ", "luật": "kỷ", "lục": "kỷ"],
        "nổ": ["lực": "nỗ"], "dể": ["dàng": "dễ", "hiểu": "dễ", "dùng": "dễ", "thương": "dễ"],
        "lảnh": ["đạo": "lãnh"],
        "bỗ": ["sung": "bổ", "ích": "bổ"], "mỡ": ["rộng": "mở", "khóa": "mở"],
        "rỏ": ["ràng": "rõ"], "vẩn": ["còn": "vẫn"], "củng": ["vậy": "cũng"], "đả": ["được": "đã"],
        "xử": ["dụng": "sử"], "xắp": ["xếp": "sắp"], "chỉnh": ["chu": "chỉn"], "chuẩn": ["đoán": "chẩn"],
        "giã": ["sử": "giả"], "rãnh": ["rỗi": "rảnh"], "dữ": ["gìn": "giữ"],
        "chắt": ["chắn": "chắc"], "suất": ["hiện": "xuất", "khẩu": "xuất"],
        "kiễm": ["tra": "kiểm"],
        "chử": ["viết": "chữ", "ký": "chữ", "cái": "chữ"], "hổn": ["hợp": "hỗn", "loạn": "hỗn"]
    ]

    // Some pairs have legitimate readings in either spelling. Offer these
    // only in a reversible review, never during live typing.
    private static let review: [String: [String: String]] = [
        "nghĩ": ["trưa": "nghỉ"], "sữa": ["chính": "sửa", "mã": "sửa"], "giành": ["cho": "dành"], "dành": ["chiến": "giành"],
        "giữ": ["liệu": "dữ"], "trân": ["thành": "chân"], "xuất": ["ăn": "suất"]
    ]

    static func following(_ word: String) -> [String: String] {
        after[word.lowercased()] ?? [:]
    }

    // Optional extra corrections. The other ambiguous pairs stay review-only.
    private static let balancedPairs = ["giành": ["cho": "dành"], "giữ": ["liệu": "dữ"],
                                        "dành": ["chiến": "giành"], "trân": ["thành": "chân"]]
    static func canStartPair(_ word: String, balanced: Bool = false) -> Bool {
        before[word.lowercased()] != nil || (balanced && balancedPairs[word.lowercased()] != nil)
    }

    static func first(_ word: String, before next: String, balanced: Bool = false) -> String? {
        let lead = word.lowercased(), following = next.lowercased()
        guard let corrected = before[lead]?[following] ?? (balanced ? balancedPairs[lead]?[following] : nil) else { return nil }
        return matchingCase(word, corrected)
    }

    static func corrected(_ word: String, hints: [String: String], next: String? = nil) -> String {
        let lower = word.lowercased()
        if let replacement = hints[lower] ?? common[lower] {
            return matchingCase(word, replacement)
        }
        if let next, let replacement = first(word, before: next) ?? review[lower]?[next.lowercased()] {
            return matchingCase(word, replacement)
        }
        return word
    }

    private static func matchingCase(_ word: String, _ replacement: String) -> String {
        if word == word.lowercased() { return replacement }
        if word == word.uppercased() { return replacement.uppercased() }
        if word.dropFirst() == word.lowercased().dropFirst() {
            return replacement.prefix(1).uppercased() + replacement.dropFirst()
        }
        return word
    }
}
