import PhotosUI
import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var pickerItem: PhotosPickerItem?
    @State private var recentRecords: [ComparisonRecord] = []
    @State private var showShortcuts = false

    var body: some View {
        NavigationStack {
            Group {
                if recentRecords.isEmpty {
                    emptyHome
                } else {
                    historyHome
                }
            }
            .background(VercelTheme.canvas)
            .navigationTitle("比價快拍")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("捷徑") { showShortcuts = true }
                        .font(VercelTheme.body(.body, weight: .medium))
                        .foregroundStyle(VercelTheme.inkStrong)
                        .frame(minHeight: VercelTheme.minTouch)
                }
            }
            .vercelScreenChrome()
            .sheet(isPresented: $showShortcuts) {
                ShortcutsGuideView(isSheet: true)
            }
        }
        .onAppear {
            recentRecords = appState.historyStore.load()
        }
        .onChange(of: pickerItem) { _, newItem in
            Task { await importPickedItem(newItem) }
        }
    }

    private var emptyHome: some View {
        VStack(spacing: 0) {
            Spacer()
            Text("選一張商品截圖，立即對比四平台價格")
                .font(VercelTheme.body(.body))
                .foregroundStyle(VercelTheme.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text("選擇截圖")
                    .font(VercelTheme.body(.headline, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: VercelTheme.controlHeight)
                    .background(VercelTheme.ink, in: RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
            }
            .padding(.horizontal, 24)
            .padding(.top, 28)
            Button("試用範例商品") {
                appState.openCrop(with: SampleScreenshotFactory.makeDemoScreenshot())
            }
            .font(VercelTheme.body(.body, weight: .medium))
            .foregroundStyle(VercelTheme.secondary)
            .frame(minHeight: VercelTheme.minTouch)
            .padding(.top, 8)
            .accessibilityIdentifier("demoButton")
            Spacer()
        }
    }

    private var historyHome: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(recentRecords) { record in
                        Button {
                            appState.reopen(record)
                        } label: {
                            HistorySummaryRow(record: record)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, 20)
            }

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text("選圖比價")
                    .font(VercelTheme.body(.headline, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: VercelTheme.controlHeight)
                    .background(VercelTheme.ink, in: RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 10)
            .background(VercelTheme.canvas)
            .overlay(alignment: .top) { Hairline() }
        }
    }

    private func importPickedItem(_ item: PhotosPickerItem?) async {
        guard let item else { return }
        if let data = try? await item.loadTransferable(type: Data.self), let image = UIImage(data: data) {
            appState.openCrop(with: image)
        }
        pickerItem = nil
    }
}

struct HistorySummaryRow: View {
    let record: ComparisonRecord

    var body: some View {
        HStack(spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 3) {
                Text(record.keyword)
                    .font(VercelTheme.body(.body, weight: .medium))
                    .foregroundStyle(VercelTheme.inkStrong)
                    .lineLimit(1)
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(VercelTheme.body(.caption))
                    .foregroundStyle(VercelTheme.secondary)
            }
            Spacer(minLength: 8)
            if let lowest = record.lowestQuote {
                Text(PriceCalculator.display(lowest.amount))
                    .font(VercelTheme.mono(.body, weight: .semibold))
                    .foregroundStyle(VercelTheme.ink)
            }
        }
        .padding(.vertical, 12)
        .overlay(alignment: .bottom) { Hairline() }
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = record.thumbnailJPEG, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 48, height: 48)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(VercelTheme.surfaceAlt)
                .frame(width: 48, height: 48)
        }
    }
}
