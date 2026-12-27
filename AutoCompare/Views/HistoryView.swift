import SwiftUI
import UIKit

struct HistoryView: View {
    @EnvironmentObject private var appState: AppState
    @State private var records: [ComparisonRecord] = []

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    VStack(spacing: 8) {
                        Text("還沒有比價紀錄")
                            .font(VercelTheme.title(.title3))
                            .foregroundStyle(VercelTheme.inkStrong)
                        Text("在比價頁記下四平台價格後，就會出現在這裡。")
                            .font(VercelTheme.body(.subheadline))
                            .foregroundStyle(VercelTheme.secondary)
                            .multilineTextAlignment(.center)
                    }
                    .padding(32)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 0) {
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
                        .padding(.horizontal, 20)
                    }
                }
            }
            .background(VercelTheme.canvas)
            .navigationTitle("比價紀錄")
            .navigationBarTitleDisplayMode(.inline)
            .vercelScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .font(VercelTheme.body(.body, weight: .medium))
                        .foregroundStyle(VercelTheme.inkStrong)
                        .frame(minHeight: VercelTheme.minTouch)
                }
            }
            .onAppear {
                records = appState.historyStore.load()
            }
        }
    }
}

private struct HistoryRow: View {
    let record: ComparisonRecord

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 8) {
                Text(record.keyword)
                    .font(VercelTheme.body(.body, weight: .semibold))
                    .foregroundStyle(VercelTheme.inkStrong)
                    .lineLimit(2)
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(VercelTheme.mono(.caption))
                    .foregroundStyle(VercelTheme.secondary)
                HStack {
                    ForEach(record.prices) { quote in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(quote.platform.shortName)
                                .font(VercelTheme.body(.caption2))
                                .foregroundStyle(VercelTheme.secondary)
                            Text(quote.priceText.isEmpty ? "—" : quote.priceText)
                                .font(VercelTheme.mono(.caption, weight: .semibold))
                                .foregroundStyle(VercelTheme.inkStrong)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                if record.lowestQuote != nil {
                    LowestPriceBadge()
                }
            }
        }
        .padding(.vertical, 14)
        .overlay(alignment: .bottom) {
            Rectangle().fill(VercelTheme.hairline).frame(height: 1)
        }
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = record.thumbnailJPEG, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 52, height: 52)
                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(VercelTheme.hairline, lineWidth: 1)
                )
        } else {
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(VercelTheme.surface)
                .frame(width: 52, height: 52)
                .overlay(
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .stroke(VercelTheme.hairline, lineWidth: 1)
                )
        }
    }
}
