import Foundation

enum PlatformURLBuilder {
    static func searchURL(platform: ShoppingPlatform, query: String) -> URL {
        let encoded = encodeQuery(query)
        let raw: String
        switch platform {
        case .taobao:
            raw = "https://s.m.taobao.com/h5?q=\(encoded)"
        case .pinduoduo:
            raw = "https://mobile.yangkeduo.com/search_result.html?search_key=\(encoded)"
        case .jd:
            raw = "https://m.jd.com/search?keyword=\(encoded)"
        case .xianyu:
            raw = "https://h5.m.goofish.com/app/idleFish-F2e/fish-mini-pha/search.html?keyword=\(encoded)"
        }
        return URL(string: raw)!
    }

    static func nativeSearchURL(platform: ShoppingPlatform, query: String) -> URL {
        let encoded = encodeQuery(query)
        let raw: String
        switch platform {
        case .taobao:
            raw = "taobao://s.taobao.com?q=\(encoded)"
        case .pinduoduo:
            raw = "pinduoduo://com.xunmeng.pinduoduo/search_result.html?search_key=\(encoded)"
        case .jd:
            let payload = #"{"category":"jump","des":"productList","keyWord":"\#(escapeJSON(query))","from":"search"}"#
            raw = "openapp.jdmobile://virtual?params=\(encodeQuery(payload))"
        case .xianyu:
            raw = "fleamarket://search?keyword=\(encoded)"
        }
        return URL(string: raw)!
    }

    static func visualSearchURL(platform: ShoppingPlatform) -> URL? {
        switch platform {
        case .taobao:
            return URL(string: "taobao://tb.cn/n/scancode")
        case .pinduoduo:
            return URL(string: "pinduoduo://com.xunmeng.pinduoduo/image_search.html")
        case .jd:
            return URL(string: "openapp.jdmobile://virtual?params=%7B%22category%22%3A%22jump%22%2C%22des%22%3A%22saoasao%22%7D")
        case .xianyu:
            return URL(string: "fleamarket://image_search")
        }
    }

    static func encodeQuery(_ query: String) -> String {
        var allowed = CharacterSet.alphanumerics
        allowed.insert(charactersIn: "-._~")
        return query.addingPercentEncoding(withAllowedCharacters: allowed) ?? query
    }

    private static func escapeJSON(_ value: String) -> String {
        value
            .replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: "\"", with: "\\\"")
    }
}
