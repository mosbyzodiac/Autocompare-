import SwiftUI
import UIKit

struct CropperView: View {
    @EnvironmentObject private var appState: AppState
    @State private var cropRect = CGRect(x: 0.08, y: 0.16, width: 0.84, height: 0.5)
    @State private var keywords: [String] = []
    @State private var searchText = ""
    @State private var isRecognizing = false
    @State private var ocrText = ""

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                if let image = appState.sourceImage {
                    CropCanvas(image: image, cropRect: $cropRect)
                        .frame(maxHeight: .infinity)
                        .background(SweetTheme.lilacSoft)
                }

                ocrPanel
            }
            .background(SweetTheme.canvasTop)
            .navigationTitle("框出寶貝範圍")
            .navigationBarTitleDisplayMode(.inline)
            .sweetScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .font(SweetTheme.rounded(.body, weight: .semibold))
                        .frame(minHeight: SweetTheme.minTouch)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("重新辨識") {
                        Task { await recognize() }
                    }
                    .font(SweetTheme.rounded(.body, weight: .semibold))
                    .disabled(isRecognizing)
                    .frame(minHeight: SweetTheme.minTouch)
                }
            }
            .task {
                await recognize()
            }
        }
    }

    private var ocrPanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                CatMascotAvatar(size: 36)
                VStack(alignment: .leading, spacing: 2) {
                    Text("小橘貓找到關鍵字了")
                        .font(SweetTheme.rounded(.subheadline, weight: .bold))
                        .foregroundStyle(SweetTheme.cocoa)
                    Text(isRecognizing ? "正在甜甜辨識中…" : "點一下就能改搜尋詞")
                        .font(SweetTheme.rounded(.caption, weight: .medium))
                        .foregroundStyle(SweetTheme.taupe)
                }
                Spacer()
                if isRecognizing {
                    ProgressView()
                        .tint(SweetTheme.strawberryDeep)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(SweetTheme.butterSoft, in: Capsule())

            if keywords.isEmpty && !isRecognizing {
                Text(ocrText.isEmpty ? "尚未辨識到商品文字，可直接手動輸入。" : "已過濾介面雜訊，請選擇或修改搜尋詞。")
                    .font(SweetTheme.rounded(.caption, weight: .medium))
                    .foregroundStyle(SweetTheme.taupe)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(keywords, id: \.self) { keyword in
                        Button(keyword) {
                            searchText = keyword
                        }
                        .font(SweetTheme.rounded(.subheadline, weight: .bold))
                        .foregroundStyle(searchText == keyword ? .white : SweetTheme.cocoa)
                        .padding(.horizontal, 14)
                        .frame(minHeight: SweetTheme.pillHeight)
                        .background(
                            searchText == keyword ? AnyShapeStyle(SweetTheme.strawberryGradient) : AnyShapeStyle(SweetTheme.lilacSoft),
                            in: Capsule()
                        )
                    }
                }
            }

            TextField("搜尋商品關鍵字", text: $searchText)
                .font(SweetTheme.rounded(.body, weight: .medium))
                .foregroundStyle(SweetTheme.cocoa)
                .padding(.horizontal, 14)
                .frame(minHeight: SweetTheme.pillHeight)
                .background(SweetTheme.marshmallow, in: Capsule())
                .overlay(Capsule().stroke(SweetTheme.hairline, lineWidth: 1))
                .accessibilityIdentifier("searchField")

            Button {
                startCompare()
            } label: {
                Text("開始四平台比價")
            }
            .buttonStyle(SweetPrimaryButtonStyle())
            .disabled(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            .accessibilityIdentifier("startCompareButton")
        }
        .padding(16)
        .background(SweetTheme.marshmallow)
    }

    private func recognize() async {
        guard let image = appState.sourceImage else { return }
        isRecognizing = true
        let cropped = image.cropped(normalizedRect: cropRect) ?? image
        appState.croppedImage = cropped
        let text = await OCRService.recognizeText(in: cropped)
        ocrText = text
        keywords = KeywordExtractor.extract(from: text)
        if searchText.isEmpty {
            searchText = KeywordExtractor.primaryQuery(from: text)
        }
        isRecognizing = false
    }

    private func startCompare() {
        guard let image = appState.sourceImage else { return }
        let cropped = image.cropped(normalizedRect: cropRect) ?? image
        appState.startCompare(cropped: cropped, query: searchText.trimmingCharacters(in: .whitespacesAndNewlines))
    }
}

private struct CropCanvas: View {
    let image: UIImage
    @Binding var cropRect: CGRect
    @State private var dragStart: CGRect?

    var body: some View {
        GeometryReader { proxy in
            let imageFrame = fittedRect(for: image.size, in: proxy.size)
            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: proxy.size.width, height: proxy.size.height)

                SweetTheme.cocoa.opacity(0.28)
                    .mask(
                        Rectangle()
                            .overlay(
                                cropOverlay(in: imageFrame)
                                    .blendMode(.destinationOut)
                            )
                    )
                    .allowsHitTesting(false)

                cropOverlay(in: imageFrame)
                    .gesture(dragGesture(in: imageFrame))

                ForEach(CropHandle.allCases, id: \.self) { handle in
                    handleView
                        .position(handle.position(in: viewRect(for: cropRect, imageFrame: imageFrame)))
                        .gesture(resizeGesture(handle: handle, imageFrame: imageFrame))
                }
            }
        }
    }

    private var handleView: some View {
        RoundedRectangle(cornerRadius: 7, style: .continuous)
            .fill(SweetTheme.strawberry)
            .frame(width: 18, height: 18)
            .overlay(
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .stroke(Color.white, lineWidth: 2)
            )
            .frame(width: SweetTheme.minTouch, height: SweetTheme.minTouch)
            .contentShape(Rectangle())
    }

    private func cropOverlay(in imageFrame: CGRect) -> some View {
        let rect = viewRect(for: cropRect, imageFrame: imageFrame)
        return RoundedRectangle(cornerRadius: 16, style: .continuous)
            .stroke(SweetTheme.strawberry, lineWidth: 3)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.06))
            )
            .frame(width: rect.width, height: rect.height)
            .position(x: rect.midX, y: rect.midY)
    }

    private func dragGesture(in imageFrame: CGRect) -> some Gesture {
        DragGesture()
            .onChanged { value in
                if dragStart == nil { dragStart = cropRect }
                guard let start = dragStart else { return }
                let dx = value.translation.width / imageFrame.width
                let dy = value.translation.height / imageFrame.height
                cropRect = clamped(CGRect(
                    x: start.origin.x + dx,
                    y: start.origin.y + dy,
                    width: start.width,
                    height: start.height
                ))
            }
            .onEnded { _ in dragStart = nil }
    }

    private func resizeGesture(handle: CropHandle, imageFrame: CGRect) -> some Gesture {
        DragGesture()
            .onChanged { value in
                if dragStart == nil { dragStart = cropRect }
                guard let start = dragStart else { return }
                let dx = value.translation.width / imageFrame.width
                let dy = value.translation.height / imageFrame.height
                cropRect = clamped(handle.resized(start, dx: dx, dy: dy))
            }
            .onEnded { _ in dragStart = nil }
    }

    private func fittedRect(for imageSize: CGSize, in bounds: CGSize) -> CGRect {
        let scale = min(bounds.width / imageSize.width, bounds.height / imageSize.height)
        let size = CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
        return CGRect(
            x: (bounds.width - size.width) / 2,
            y: (bounds.height - size.height) / 2,
            width: size.width,
            height: size.height
        )
    }

    private func viewRect(for normalized: CGRect, imageFrame: CGRect) -> CGRect {
        CGRect(
            x: imageFrame.minX + normalized.minX * imageFrame.width,
            y: imageFrame.minY + normalized.minY * imageFrame.height,
            width: normalized.width * imageFrame.width,
            height: normalized.height * imageFrame.height
        )
    }

    private func clamped(_ rect: CGRect) -> CGRect {
        var result = rect
        result.size.width = min(max(result.width, 0.18), 1)
        result.size.height = min(max(result.height, 0.18), 1)
        result.origin.x = min(max(result.origin.x, 0), 1 - result.width)
        result.origin.y = min(max(result.origin.y, 0), 1 - result.height)
        return result
    }
}

private enum CropHandle: CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight

    func position(in rect: CGRect) -> CGPoint {
        switch self {
        case .topLeft: return CGPoint(x: rect.minX, y: rect.minY)
        case .topRight: return CGPoint(x: rect.maxX, y: rect.minY)
        case .bottomLeft: return CGPoint(x: rect.minX, y: rect.maxY)
        case .bottomRight: return CGPoint(x: rect.maxX, y: rect.maxY)
        }
    }

    func resized(_ start: CGRect, dx: CGFloat, dy: CGFloat) -> CGRect {
        var rect = start
        switch self {
        case .topLeft:
            rect.origin.x += dx
            rect.origin.y += dy
            rect.size.width -= dx
            rect.size.height -= dy
        case .topRight:
            rect.origin.y += dy
            rect.size.width += dx
            rect.size.height -= dy
        case .bottomLeft:
            rect.origin.x += dx
            rect.size.width -= dx
            rect.size.height += dy
        case .bottomRight:
            rect.size.width += dx
            rect.size.height += dy
        }
        return rect
    }
}

extension UIImage {
    func cropped(normalizedRect: CGRect) -> UIImage? {
        guard let cgImage else { return nil }
        let width = CGFloat(cgImage.width)
        let height = CGFloat(cgImage.height)
        let rect = CGRect(
            x: normalizedRect.minX * width,
            y: normalizedRect.minY * height,
            width: normalizedRect.width * width,
            height: normalizedRect.height * height
        ).integral
        guard let cropped = cgImage.cropping(to: rect) else { return nil }
        return UIImage(cgImage: cropped, scale: scale, orientation: imageOrientation)
    }
}
