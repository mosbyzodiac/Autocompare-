import Foundation

enum ShoppingPlatform: String, CaseIterable, Identifiable, Codable, Hashable {
    case taobao
    case pinduoduo
    case jd
    case xianyu

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .taobao: return "淘寶／天貓"
        case .pinduoduo: return "拼多多"
        case .jd: return "京東"
        case .xianyu: return "閒魚"
        }
    }

    var shortName: String {
        switch self {
        case .taobao: return "淘寶"
        case .pinduoduo: return "拼多多"
        case .jd: return "京東"
        case .xianyu: return "閒魚"
        }
    }

    var symbolName: String {
        switch self {
        case .taobao: return "bag.fill"
        case .pinduoduo: return "cart.fill"
        case .jd: return "shippingbox.fill"
        case .xianyu: return "fish.fill"
        }
    }
}
