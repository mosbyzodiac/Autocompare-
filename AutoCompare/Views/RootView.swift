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
            }
        }
        .preferredColorScheme(.light)
        .tint(VercelTheme.ink)
    }
}
