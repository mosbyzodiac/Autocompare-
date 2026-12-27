import SwiftUI

struct RootView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        Group {
            switch appState.route {
            case .home:
                HomeView()
            case .crop:
                CropperView()
            case .compare:
                ComparisonView()
            case .history:
                HistoryView()
            case .shortcuts:
                ShortcutsGuideView()
            }
        }
        .preferredColorScheme(.light)
        .tint(SweetTheme.strawberryDeep)
        .animation(.easeInOut(duration: 0.2), value: appState.route)
    }
}
