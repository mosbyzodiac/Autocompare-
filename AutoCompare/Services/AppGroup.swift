import Foundation

enum AppGroup {
    static let identifier = "group.com.autocompare.shared"
    static let pendingImageFileName = "pending-import.jpg"
    static let pendingFlagKey = "pendingImportAvailable"
    static let urlScheme = "autocompare"
    static let importURL = URL(string: "autocompare://import")!
}
