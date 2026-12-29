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
                        .foregroundStyle(VercelTheme.ink)
                        .frame(minHeight: VercelTheme.minTouch)
                }
            }
            .vercelScreenChrome()
            .sheet(isPresented: $showShortcuts) {
                ShortcutsGuideView()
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
            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text("選擇截圖")
            }
            .buttonStyle(VercelPrimaryButtonStyle())
            .padding(.horizontal, 24)
            Button("試用範例商品") {
                appState.openCrop(with: SampleScreenshotFactory.makeDemoScreenshot())
            }
            .font(.body)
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
                        .contextMenu {
                            Button("刪除", role: .destructive) {
                                try? appState.historyStore.delete(id: record.id)
                                recentRecords = appState.historyStore.load()
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
            }

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Text("選圖比價")
            }
            .buttonStyle(VercelPrimaryButtonStyle())
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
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
            VStack(alignment: .leading, spacing: 4) {
                Text(record.keyword)
                    .font(.body)
                    .foregroundStyle(VercelTheme.ink)
                    .lineLimit(2)
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(VercelTheme.secondary)
            }
            Spacer(minLength: 8)
            if let lowest = record.lowestQuote {
                Text(PriceCalculator.display(lowest.amount))
                    .font(.body.weight(.semibold))
                    .monospacedDigit()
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
                .clipShape(RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: VercelTheme.radius, style: .continuous)
                .fill(VercelTheme.fill)
                .frame(width: 48, height: 48)
        }
    }
}
