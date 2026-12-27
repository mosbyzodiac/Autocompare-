import SwiftUI
import UIKit

struct HistoryView: View {
    @EnvironmentObject private var appState: AppState
    @State private var records: [ComparisonRecord] = []

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    emptyState
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(records) { record in
                                Button {
                                    appState.reopen(record)
                                } label: {
                                    HistoryRow(record: record)
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button("刪除", role: .destructive) {
                                        try? appState.historyStore.delete(id: record.id)
                                        records = appState.historyStore.load()
                                    }
                                }
                            }
                        }
                        .padding(16)
                    }
                }
            }
            .background(SweetCanvasBackground())
            .navigationTitle("比價紀錄")
            .navigationBarTitleDisplayMode(.inline)
            .sweetScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .font(SweetTheme.rounded(.body, weight: .semibold))
                        .frame(minHeight: SweetTheme.minTouch)
                }
            }
            .onAppear {
                records = appState.historyStore.load()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 14) {
            CatMascotAvatar(size: 88)
            Text("還沒有比價紀錄")
                .font(SweetTheme.rounded(.title3, weight: .bold))
                .foregroundStyle(SweetTheme.cocoa)
            Text("記下四平台價格後，小橘貓會把最甜最低價標在這裡。")
                .font(SweetTheme.rounded(.subheadline, weight: .medium))
                .foregroundStyle(SweetTheme.taupe)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

private struct HistoryRow: View {
    let record: ComparisonRecord

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 8) {
                Text(record.keyword)
                    .font(SweetTheme.rounded(.headline, weight: .bold))
                    .foregroundStyle(SweetTheme.cocoa)
                    .lineLimit(2)
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(SweetTheme.rounded(.caption, weight: .medium))
                    .foregroundStyle(SweetTheme.taupe)
                HStack {
                    ForEach(record.prices) { quote in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(quote.platform.shortName)
                                .font(SweetTheme.rounded(.caption2, weight: .semibold))
                                .foregroundStyle(SweetTheme.taupe)
                            Text(quote.priceText.isEmpty ? "—" : quote.priceText)
                                .font(SweetTheme.rounded(.caption, weight: .bold))
                                .monospacedDigit()
                                .foregroundStyle(SweetTheme.cocoa)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                if let lowest = record.lowestQuote {
                    HStack(spacing: 8) {
                        CatMascotAvatar(size: 22)
                        Text("最甜最低價 \(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                            .font(SweetTheme.rounded(.caption, weight: .bold))
                            .foregroundStyle(SweetTheme.cocoa)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(SweetTheme.matchaSoft, in: Capsule())
                    }
                }
            }
        }
        .padding(14)
        .sweetCard()
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = record.thumbnailJPEG, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(SweetTheme.lilacSoft)
                .frame(width: 56, height: 56)
                .overlay(CatMascotAvatar(size: 36))
        }
    }
}
