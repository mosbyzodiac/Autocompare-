import PhotosUI
import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var pickerItem: PhotosPickerItem?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    header
                    demoButton
                    importRow
                    shortcutsCard
                    historyCard
                    platformRow
                }
                .padding(20)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("比價快拍")
            .navigationBarTitleDisplayMode(.large)
        }
        .onChange(of: pickerItem) { _, newItem in
            Task { await importPickedItem(newItem) }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("截一張圖，立刻比四個平台")
                .font(.title2.weight(.bold))
            Text("適合小紅書關閉下載的筆記。擷取畫面後會直接進入裁切、辨識，並打開淘寶／天貓、拼多多、京東、閒魚比價頁。")
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    private var demoButton: some View {
        Button {
            appState.openCrop(with: SampleScreenshotFactory.makeDemoScreenshot())
        } label: {
            HStack(spacing: 14) {
                Image(systemName: "sparkles.rectangle.stack")
                    .font(.title2)
                VStack(alignment: .leading, spacing: 4) {
                    Text("範例截圖體驗")
                        .font(.headline)
                    Text("模擬器也能立刻走完裁切、OCR 與四平台比價")
                        .font(.caption)
                        .opacity(0.9)
                }
                Spacer()
                Image(systemName: "chevron.right")
            }
            .foregroundStyle(.white)
            .padding(18)
            .background(
                LinearGradient(
                    colors: [Color.accentColor, Color.accentColor.opacity(0.78)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
        }
        .buttonStyle(.plain)
        .accessibilityIdentifier("demoButton")
    }

    private var importRow: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            Label("從相簿匯入截圖", systemImage: "photo.on.rectangle")
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private var shortcutsCard: some View {
        Button {
            appState.route = .shortcuts
        } label: {
            card(
                title: "一鍵截圖捷徑",
                subtitle: "設定「擷取螢幕截圖 → 傳給比價快拍」，綁定背面輕點或動作按鈕。",
                systemImage: "hand.tap.fill"
            )
        }
        .buttonStyle(.plain)
    }

    private var historyCard: some View {
        Button {
            appState.route = .history
        } label: {
            card(
                title: "比價紀錄",
                subtitle: "查看已記錄的四平台價格、最低價與價差。",
                systemImage: "clock.arrow.circlepath"
            )
        }
        .buttonStyle(.plain)
    }

    private var platformRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("支援平台")
                .font(.headline)
            HStack(spacing: 10) {
                ForEach(ShoppingPlatform.allCases) { platform in
                    VStack(spacing: 8) {
                        Image(systemName: platform.symbolName)
                            .font(.title3)
                        Text(platform.shortName)
                            .font(.caption.weight(.semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
        }
    }

    private func card(title: String, subtitle: String, systemImage: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(Color.accentColor)
                .frame(width: 28)
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                    .foregroundStyle(.primary)
                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.leading)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .foregroundStyle(.tertiary)
        }
        .padding(16)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func importPickedItem(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
            appState.openCrop(with: image)
        }
        pickerItem = nil
    }
}
