import SwiftUI

struct ShortcutsGuideView: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    step(1, "打開「捷徑」App", "點右上角 +，名稱可設為「比價快拍」。")
                    step(2, "加入「擷取螢幕截圖」", "搜尋並加入系統動作「擷取螢幕截圖」。")
                    step(3, "加入「傳給比價快拍」", "把截圖接到這個動作，並打開「執行時打開 App」。")
                    step(4, "綁定背面輕點", "設定 → 輔助使用 → 觸控 → 背面輕點。")
                    step(5, "或綁定動作按鈕", "iPhone 15 Pro 以後可把動作按鈕設成這個捷徑。")
                    step(6, "或用分享延伸功能", "截圖預覽或相簿分享時選擇「比價快拍」。")
                }
                .padding(.horizontal, 16)
            }
            .background(VercelTheme.canvas)
            .navigationTitle("捷徑")
            .navigationBarTitleDisplayMode(.inline)
            .vercelScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("關閉") { dismiss() }
                        .foregroundStyle(VercelTheme.ink)
                        .frame(minHeight: VercelTheme.minTouch)
                }
            }
        }
    }

    private func step(_ number: Int, _ title: String, _ detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(.body.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(VercelTheme.ink)
                .frame(width: 16, alignment: .leading)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(VercelTheme.ink)
                Text(detail)
                    .font(.subheadline)
                    .foregroundStyle(VercelTheme.secondary)
            }
        }
        .padding(.vertical, 16)
        .overlay(alignment: .bottom) { Hairline() }
    }
}
