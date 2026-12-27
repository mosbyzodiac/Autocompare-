import SwiftUI

struct ShortcutsGuideView: View {
    @EnvironmentObject private var appState: AppState
    @Environment(\.dismiss) private var dismiss
    var isSheet = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("把截圖變成一鍵比價")
                        .font(VercelTheme.title(.title2))
                        .tracking(-0.4)
                        .foregroundStyle(VercelTheme.ink)
                        .padding(.bottom, 8)
                    Text("小紅書關閉下載時，用系統截圖就能把畫面送進比價快拍。")
                        .font(VercelTheme.body(.body))
                        .foregroundStyle(VercelTheme.secondary)
                        .padding(.bottom, 20)

                    step(number: 1, title: "打開「捷徑」App", detail: "點右上角 + 新增捷徑，名稱可設為「比價快拍」。")
                    step(number: 2, title: "加入「擷取螢幕截圖」", detail: "搜尋並加入系統動作「擷取螢幕截圖」。")
                    step(number: 3, title: "加入「傳給比價快拍」", detail: "把截圖接到這個動作，並確認「執行時打開 App」已開啟。")
                    step(number: 4, title: "綁定背面輕點", detail: "設定 → 輔助使用 → 觸控 → 背面輕點，選擇剛做好的捷徑。")
                    step(number: 5, title: "或綁定動作按鈕", detail: "iPhone 15 Pro 以後可把動作按鈕設成這個捷徑。")
                    step(number: 6, title: "也可以用分享延伸功能", detail: "截圖預覽或相簿分享時選擇「比價快拍」。")
                }
                .padding(20)
            }
            .background(VercelTheme.canvas)
            .navigationTitle("捷徑設定")
            .navigationBarTitleDisplayMode(.inline)
            .vercelScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button(isSheet ? "關閉" : "返回") {
                        if isSheet {
                            dismiss()
                        } else {
                            appState.route = .home
                        }
                    }
                    .font(VercelTheme.body(.body, weight: .medium))
                    .foregroundStyle(VercelTheme.inkStrong)
                    .frame(minHeight: VercelTheme.minTouch)
                }
            }
        }
    }

    private func step(number: Int, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(VercelTheme.mono(.subheadline, weight: .semibold))
                .foregroundStyle(VercelTheme.inkStrong)
                .frame(width: 24, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(VercelTheme.body(.body, weight: .semibold))
                    .foregroundStyle(VercelTheme.inkStrong)
                Text(detail)
                    .font(VercelTheme.body(.subheadline))
                    .foregroundStyle(VercelTheme.secondary)
            }
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            Rectangle().fill(VercelTheme.hairline).frame(height: 1)
        }
    }
}
