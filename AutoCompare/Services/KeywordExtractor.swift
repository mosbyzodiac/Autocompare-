import Foundation

enum KeywordExtractor {
    private static let chromePhrases: Set<String> = [
        "小紅書", "小红书", "關注", "关注", "已關注", "已关注", "點讚", "点赞", "讚", "赞",
        "收藏", "評論", "评论", "分享", "說點什麼", "说点什么", "說點什麼...", "说点什么...",
        "筆記", "笔记", "展開", "展开", "收起", "翻譯", "翻译", "不喜歡", "不喜欢", "舉報", "举报",
        "作者", "粉絲", "粉丝", "獲讚", "获赞", "私信", "首頁", "首页", "購物", "购物", "消息",
        "我", "留言", "回覆", "回复", "查看更多", "全文", "複製連結", "复制链接", "儲存", "保存",
        "編輯", "编辑", "刪除", "删除", "更多", "推薦", "推荐", "發現", "发现", "附近",
        "直播", "影片", "视频", "圖片", "图片", "滑動查看", "滑动查看", "長按", "长按"
    ]

    static func extract(from ocrText: String) -> [String] {
        let lines = ocrText
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var seen = Set<String>()
        var keywords: [String] = []

        for line in lines {
            let cleaned = collapseWhitespace(line)
            guard isUsefulKeyword(cleaned) else { continue }
            let key = cleaned.lowercased()
            guard !seen.contains(key) else { continue }
            seen.insert(key)
            keywords.append(cleaned)
        }

        return keywords.sorted { lhs, rhs in
            score(lhs) > score(rhs)
        }
    }

    static func primaryQuery(from ocrText: String) -> String {
        let keywords = extract(from: ocrText)
        guard let best = keywords.first else { return "" }
        if best.count >= 6 {
            return best
        }
        return keywords.prefix(3).joined(separator: " ")
    }

    private static func collapseWhitespace(_ text: String) -> String {
        text.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private static func isUsefulKeyword(_ text: String) -> Bool {
        if text.count < 2 { return false }
        if chromePhrases.contains(text) { return false }
        if chromePhrases.contains(text.replacingOccurrences(of: ".", with: "")) { return false }

        let strippedChrome = chromePhrases.contains { phrase in
            text == phrase || text.hasPrefix(phrase) && text.count <= phrase.count + 3
        }
        if strippedChrome { return false }

        if text.range(of: #"^https?://"#, options: .regularExpression) != nil { return false }
        if text.range(of: #"^\d{4}[-/.年]\d{1,2}"#, options: .regularExpression) != nil { return false }
        if text.range(of: #"^[\d.,]+[萬万千kKwW]?$"#, options: .regularExpression) != nil { return false }
        if text.range(of: #"^[¥$￥]?\d+([.,]\d+)?元?$"#, options: .regularExpression) != nil { return false }

        let letters = text.unicodeScalars.filter { CharacterSet.letters.contains($0) || CharacterSet.decimalDigits.contains($0) }
        if letters.isEmpty { return false }

        let punctuation = text.unicodeScalars.filter { CharacterSet.punctuationCharacters.contains($0) || CharacterSet.symbols.contains($0) }
        if punctuation.count > text.count / 2 { return false }

        return true
    }

    private static func score(_ text: String) -> Int {
        var value = min(text.count, 40)
        if text.range(of: #"[A-Za-z]{2,}\s*-?\s*\d+"#, options: .regularExpression) != nil {
            value += 20
        }
        if text.range(of: #"[\u4E00-\u9FFF]"#, options: .regularExpression) != nil {
            value += 10
        }
        if text.contains(" ") { value += 4 }
        return value
    }
}
