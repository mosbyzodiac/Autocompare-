import PhotosUI
import SwiftUI
import UIKit

struct HomeView: View {
    @EnvironmentObject private var appState: AppState
    @State private var pickerItem: PhotosPickerItem?
    @State private var recentRecords: [ComparisonRecord] = []

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header
                    heroCard
                    actionStack
                    recentHistory
                    platformRow
                }
                .padding(20)
            }
            .background(SweetCanvasBackground())
            .navigationTitle("比價快拍")
            .navigationBarTitleDisplayMode(.inline)
            .sweetScreenChrome()
        }
        .onAppear {
            recentRecords = Array(appState.historyStore.load().prefix(2))
        }
        .onChange(of: pickerItem) { _, newItem in
            Task { await importPickedItem(newItem) }
        }
    }

    private var header: some View {
        HStack(spacing: 12) {
            CatMascotAvatar(size: 46)
            VStack(alignment: .leading, spacing: 4) {
                Text("比價快拍")
                    .font(SweetTheme.rounded(.title2, weight: .bold))
                    .foregroundStyle(SweetTheme.cocoa)
                Text("小橘貓幫你找最甜價")
                    .font(SweetTheme.rounded(.subheadline, weight: .semibold))
                    .foregroundStyle(SweetTheme.taupe)
            }
            Spacer()
            Image(systemName: "heart.fill")
                .foregroundStyle(SweetTheme.strawberry)
                .accessibilityHidden(true)
        }
    }

    private var heroCard: some View {
        ZStack(alignment: .leading) {
            Image("CatMascotHero")
                .resizable()
                .scaledToFill()
                .frame(maxWidth: .infinity)
                .frame(height: 248)
                .offset(x: 28)
                .clipped()

            LinearGradient(
                colors: [
                    Color(red: 1, green: 247 / 255, blue: 236 / 255).opacity(0.92),
                    Color(red: 1, green: 247 / 255, blue: 236 / 255).opacity(0.55),
                    .clear
                ],
                startPoint: .leading,
                endPoint: .trailing
            )

            VStack(alignment: .leading, spacing: 8) {
                Text("喵～今天想比價？")
                    .font(SweetTheme.rounded(.caption, weight: .bold))
                    .foregroundStyle(SweetTheme.strawberryDeep)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(SweetTheme.butterSoft, in: Capsule())
                Text("截一張圖\n立刻比四個平台")
                    .font(SweetTheme.rounded(.title3, weight: .bold))
                    .foregroundStyle(SweetTheme.cocoa)
                    .fixedSize(horizontal: false, vertical: true)
                Text("淘寶、拼多多、京東、閒魚一次看完。")
                    .font(SweetTheme.rounded(.footnote, weight: .medium))
                    .foregroundStyle(SweetTheme.taupe)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 168, alignment: .leading)
            .padding(.leading, 16)
            .padding(.vertical, 16)
        }
        .frame(height: 248)
        .clipShape(RoundedRectangle(cornerRadius: SweetTheme.cardRadius, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: SweetTheme.cardRadius, style: .continuous)
                .stroke(SweetTheme.hairline, lineWidth: 1)
        )
        .shadow(color: SweetTheme.shadowPink.opacity(0.12), radius: 14, y: 6)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("喵～今天想比價？小橘貓幫你找最甜價")
    }

    private var actionStack: some View {
        VStack(spacing: 12) {
            Button {
                appState.openCrop(with: SampleScreenshotFactory.makeDemoScreenshot())
            } label: {
                Label("範例截圖體驗", systemImage: "sparkles")
            }
            .buttonStyle(SweetPrimaryButtonStyle())
            .accessibilityIdentifier("demoButton")

            PhotosPicker(selection: $pickerItem, matching: .images) {
                Label("匯入相簿截圖", systemImage: "photo.on.rectangle")
                    .font(SweetTheme.rounded(.headline, weight: .bold))
                    .foregroundStyle(SweetTheme.cocoa)
                    .frame(maxWidth: .infinity, minHeight: SweetTheme.pillHeight)
                    .background(SweetTheme.marshmallow, in: Capsule())
                    .overlay(Capsule().stroke(SweetTheme.hairline, lineWidth: 1))
            }

            Button {
                appState.route = .shortcuts
            } label: {
                Label("背面輕點一鍵截圖教學", systemImage: "pawprint.fill")
            }
            .buttonStyle(SweetSecondaryButtonStyle(fill: SweetTheme.lilacSoft))

            Button {
                appState.route = .history
            } label: {
                Label("比價紀錄", systemImage: "heart.fill")
            }
            .buttonStyle(SweetSecondaryButtonStyle(fill: SweetTheme.butterSoft))
        }
    }

    private var recentHistory: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("最近的甜甜價")
                .font(SweetTheme.rounded(.headline, weight: .bold))
                .foregroundStyle(SweetTheme.cocoa)

            if recentRecords.isEmpty {
                HStack(spacing: 12) {
                    CatMascotAvatar(size: 42)
                    Text("還沒有紀錄。完成一次比價後，最甜最低價會出現在這裡。")
                        .font(SweetTheme.rounded(.subheadline, weight: .medium))
                        .foregroundStyle(SweetTheme.taupe)
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .sweetCard()
            } else {
                ForEach(recentRecords) { record in
                    Button {
                        appState.reopen(record)
                    } label: {
                        HStack(spacing: 12) {
                            CatMascotAvatar(size: 36)
                            VStack(alignment: .leading, spacing: 4) {
                                Text(record.keyword)
                                    .font(SweetTheme.rounded(.subheadline, weight: .bold))
                                    .foregroundStyle(SweetTheme.cocoa)
                                    .lineLimit(1)
                                if let lowest = record.lowestQuote {
                                    Text("最甜最低價 \(lowest.platform.shortName) \(PriceCalculator.display(lowest.amount))")
                                        .font(SweetTheme.rounded(.caption, weight: .bold))
                                        .foregroundStyle(SweetTheme.cocoa)
                                        .padding(.horizontal, 8)
                                        .padding(.vertical, 4)
                                        .background(SweetTheme.matchaSoft, in: Capsule())
                                }
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .foregroundStyle(SweetTheme.taupe)
                        }
                        .padding(14)
                        .sweetCard()
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var platformRow: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("支援平台")
                .font(SweetTheme.rounded(.headline, weight: .bold))
                .foregroundStyle(SweetTheme.cocoa)
            HStack(spacing: 10) {
                ForEach(ShoppingPlatform.allCases) { platform in
                    VStack(spacing: 8) {
                        Image(systemName: platform.symbolName)
                            .font(.title3)
                            .foregroundStyle(SweetTheme.strawberryDeep)
                        Text(platform.shortName)
                            .font(SweetTheme.rounded(.caption, weight: .bold))
                            .foregroundStyle(SweetTheme.cocoa)
                    }
                    .frame(maxWidth: .infinity, minHeight: 76)
                    .background(SweetTheme.marshmallow, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(SweetTheme.hairline, lineWidth: 1)
                    )
                }
            }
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
