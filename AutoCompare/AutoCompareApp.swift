import SwiftUI

@main
struct AutoCompareApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .preferredColorScheme(.light)
                .onOpenURL { url in
                    guard url.scheme == AppGroup.urlScheme else { return }
                    appState.consumePendingImportIfNeeded()
                }
                .onReceive(NotificationCenter.default.publisher(for: .autoCompareImportReady)) { _ in
                    appState.consumePendingImportIfNeeded()
                }
                .onAppear {
                    appState.consumePendingImportIfNeeded()
                }
        }
    }
}
