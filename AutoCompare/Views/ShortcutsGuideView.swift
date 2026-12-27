import SwiftUI

struct ShortcutsGuideView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    HStack(spacing: 12) {
                        CatMascotAvatar(size: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("把截圖變成一鍵比價")
                                .font(SweetTheme.rounded(.title2, weight: .bold))
                                .foregroundStyle(SweetTheme.cocoa)
                            Text("小橘貓幫你找最甜價")
                                .font(SweetTheme.rounded(.subheadline, weight: .semibold))
                                .foregroundStyle(SweetTheme.taupe)
                        }
                    }
                    Text("小紅書作者關閉下載時，用系統截圖就能把畫面送進比價快拍。完成後會直接打開四平台比價視窗。")
                        .font(SweetTheme.rounded(.body, weight: .medium))
                        .foregroundStyle(SweetTheme.taupe)

                    step(number: 1, title: "打開「捷徑」App", detail: "點右上角 + 新增捷徑，名稱可設為「比價快拍」。")
                    step(number: 2, title: "加入「擷取螢幕截圖」", detail: "搜尋並加入系統動作「擷取螢幕截圖」。執行時會拍下目前畫面，不必先下載小紅書圖片。")
                    step(number: 3, title: "加入「傳給比價快拍」", detail: "搜尋比價快拍的動作「傳給比價快拍」，把上一步的截圖接到這個動作。確認「執行時打開 App」已開啟。")
                    step(number: 4, title: "綁定背面輕點", detail: "到設定 → 輔助使用 → 觸控 → 背面輕點 → 點兩下或點三下，選擇剛做好的捷徑。")
                    step(number: 5, title: "或綁定動作按鈕", detail: "iPhone 15 Pro 以後：設定 → 動作按鈕 → 捷徑 → 選擇「比價快拍」。之後在小紅書筆記頁按一下就能截圖比價。")
                    step(number: 6, title: "也可以用分享延伸功能", detail: "截圖預覽或相簿分享時，選擇「比價快拍」，App 會以 autocompare://import 開啟並進入裁切流程。")

                    VStack(alignment: .leading, spacing: 8) {
                        Text("捷徑只要兩步")
                            .font(SweetTheme.rounded(.headline, weight: .bold))
                            .foregroundStyle(SweetTheme.cocoa)
                        Text("1. 擷取螢幕截圖\n2. 傳給比價快拍")
                            .font(SweetTheme.rounded(.body, weight: .semibold))
                            .foregroundStyle(SweetTheme.cocoa)
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(SweetTheme.butterSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .padding(14)
                    .sweetCard()
                }
                .padding(20)
            }
            .background(SweetCanvasBackground())
            .navigationTitle("捷徑設定")
            .navigationBarTitleDisplayMode(.inline)
            .sweetScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .font(SweetTheme.rounded(.body, weight: .semibold))
                        .frame(minHeight: SweetTheme.minTouch)
                }
            }
        }
    }

    private func step(number: Int, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Text("\(number)")
                .font(SweetTheme.rounded(.headline, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 28, height: 28)
                .background(SweetTheme.strawberryGradient, in: Circle())
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(SweetTheme.rounded(.headline, weight: .bold))
                    .foregroundStyle(SweetTheme.cocoa)
                Text(detail)
                    .font(SweetTheme.rounded(.subheadline, weight: .medium))
                    .foregroundStyle(SweetTheme.taupe)
            }
        }
        .padding(14)
        .sweetCard()
    }
}
