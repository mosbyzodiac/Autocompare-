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
            .background(CyberScreenBackground())
            .navigationTitle("比價紀錄")
            .navigationBarTitleDisplayMode(.inline)
            .cyberScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .frame(minHeight: CyberTheme.minTouch)
                }
            }
            .onAppear {
                records = appState.historyStore.load()
            }
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            CyberCatAvatar(size: 84)
            Text("還沒有比價紀錄")
                .font(.title3.weight(.bold))
                .foregroundStyle(CyberTheme.textPrimary)
            Text("在比價頁記下四平台價格後，雷達貓會把最低價標在這裡。")
                .font(.subheadline)
                .foregroundStyle(CyberTheme.textSecondary)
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
                    .font(.headline)
                    .foregroundStyle(CyberTheme.textPrimary)
                    .lineLimit(2)
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption.monospacedDigit())
                    .foregroundStyle(CyberTheme.textSecondary)
                HStack {
                    ForEach(record.prices) { quote in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(quote.platform.shortName)
                                .font(.caption2)
                                .foregroundStyle(CyberTheme.textSecondary)
                            Text(quote.priceText.isEmpty ? "—" : quote.priceText)
                                .font(.caption.weight(.semibold).monospacedDigit())
                                .foregroundStyle(record.lowestQuote?.platform == quote.platform ? CyberTheme.lime : CyberTheme.textPrimary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                if let lowest = record.lowestQuote {
                    HStack(spacing: 8) {
                        CyberCatAvatar(size: 22)
                        Text("全網最低價 \(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                            .font(.caption.weight(.semibold).monospacedDigit())
                            .foregroundStyle(CyberTheme.obsidian)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 5)
                            .background(CyberTheme.lime, in: Capsule())
                    }
                }
            }
        }
        .padding(14)
        .cyberCard(glow: record.lowestQuote == nil ? CyberTheme.cyan : CyberTheme.lime)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = record.thumbnailJPEG, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(CyberTheme.cyan.opacity(0.4), lineWidth: 1)
                )
        } else {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(CyberTheme.slateRaised)
                .frame(width: 56, height: 56)
                .overlay(CyberCatAvatar(size: 36))
        }
    }
}
