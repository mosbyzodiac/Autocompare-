import SwiftUI
import UIKit

struct HistoryView: View {
    @EnvironmentObject private var appState: AppState
    @State private var records: [ComparisonRecord] = []

    var body: some View {
        NavigationStack {
            Group {
                if records.isEmpty {
                    ContentUnavailableView(
                        "還沒有比價紀錄",
                        systemImage: "tray",
                        description: Text("在比價頁記下四平台價格後，就會出現在這裡。")
                    )
                } else {
                    List {
                        ForEach(records) { record in
                            Button {
                                appState.reopen(record)
                            } label: {
                                HistoryRow(record: record)
                            }
                        }
                        .onDelete(perform: delete)
                    }
                    .listStyle(.insetGrouped)
                }
            }
            .navigationTitle("比價紀錄")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                }
            }
            .onAppear {
                records = appState.historyStore.load()
            }
        }
    }

    private func delete(at offsets: IndexSet) {
        for index in offsets {
            try? appState.historyStore.delete(id: records[index].id)
        }
        records = appState.historyStore.load()
    }
}

private struct HistoryRow: View {
    let record: ComparisonRecord

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            thumbnail
            VStack(alignment: .leading, spacing: 6) {
                Text(record.keyword)
                    .font(.headline)
                    .foregroundStyle(.primary)
                    .lineLimit(2)
                Text(record.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                HStack {
                    ForEach(record.prices) { quote in
                        VStack(alignment: .leading, spacing: 2) {
                            Text(quote.platform.shortName)
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(quote.priceText.isEmpty ? "—" : quote.priceText)
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(record.lowestQuote?.platform == quote.platform ? Color.green : Color.primary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                if let lowest = record.lowestQuote {
                    Text("全網最低價 \(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.green)
                }
            }
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private var thumbnail: some View {
        if let data = record.thumbnailJPEG, let image = UIImage(data: data) {
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: 56, height: 56)
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        } else {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color(.tertiarySystemFill))
                .frame(width: 56, height: 56)
                .overlay(Image(systemName: "photo"))
        }
    }
}
