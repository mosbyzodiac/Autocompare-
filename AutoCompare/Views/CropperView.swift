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
            GeometryReader { proxy in
                VStack(spacing: 0) {
                    if let image = appState.sourceImage {
                        CropCanvas(image: image, cropRect: $cropRect)
                            .frame(height: proxy.size.height * 0.60)
                            .background(Color(red: 247 / 255, green: 247 / 255, blue: 247 / 255))
                    }

                    ocrPanel
                }
            }
            .background(VercelTheme.canvas)
            .navigationTitle("框選商品")
            .navigationBarTitleDisplayMode(.inline)
            .vercelScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        appState.route = .home
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.body.weight(.semibold))
                            .foregroundStyle(VercelTheme.inkStrong)
                            .frame(width: VercelTheme.minTouch, height: VercelTheme.minTouch)
                    }
                    .accessibilityLabel("返回")
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("重新辨識") {
                        Task { await recognize() }
                    }
                    .font(VercelTheme.body(.body, weight: .medium))
                    .foregroundStyle(VercelTheme.secondary)
                    .disabled(isRecognizing)
                    .frame(minHeight: VercelTheme.minTouch)
                }
            }
            .task {
                await recognize()
            }
        }
    }

    private var alternateKeywords: [String] {
        keywords.filter { $0 != searchText }
    }

    private var ocrPanel: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .foregroundStyle(VercelTheme.secondary)
                TextField("搜尋商品", text: $searchText)
                    .font(VercelTheme.body(.body))
                    .foregroundStyle(VercelTheme.inkStrong)
                    .accessibilityIdentifier("searchField")
                if isRecognizing {
                    ProgressView()
                        .tint(VercelTheme.ink)
                } else if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(VercelTheme.muted)
                            .frame(width: VercelTheme.minTouch, height: VercelTheme.minTouch)
                    }
                    .accessibilityLabel("清除")
                }
            }
            .padding(.leading, 12)
            .frame(minHeight: VercelTheme.controlHeight)
            .background(VercelTheme.surfaceAlt, in: RoundedRectangle(cornerRadius: 10, style: .continuous))

            if !alternateKeywords.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(alternateKeywords, id: \.self) { keyword in
                            Button(keyword) {
                                searchText = keyword
                            }
                            .font(VercelTheme.body(.subheadline))
                            .foregroundStyle(VercelTheme.inkStrong)
                            .padding(.horizontal, 12)
                            .frame(minHeight: 36)
                            .background(VercelTheme.surfaceAlt, in: Capsule())
                        }
                    }
                }
            }

            Spacer(minLength: 0)

            Button("開始比價") {
                startCompare()
            }
            .buttonStyle(VercelPrimaryButtonStyle())
            .disabled(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1)
            .accessibilityIdentifier("startCompareButton")
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 12)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(VercelTheme.canvas)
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

                Color.black.opacity(0.22)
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
        Color.clear
            .frame(width: VercelTheme.minTouch, height: VercelTheme.minTouch)
            .contentShape(Rectangle())
    }

    private func cropOverlay(in imageFrame: CGRect) -> some View {
        let rect = viewRect(for: cropRect, imageFrame: imageFrame)
        return CropCorners()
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

private struct CropCorners: View {
    private let length: CGFloat = 18
    private let thickness: CGFloat = 2

    var body: some View {
        ZStack {
            corner.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            corner.rotationEffect(.degrees(90)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            corner.rotationEffect(.degrees(-90)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            corner.rotationEffect(.degrees(180)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
        .allowsHitTesting(false)
    }

    private var corner: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(VercelTheme.ink).frame(width: length, height: thickness)
            Rectangle().fill(VercelTheme.ink).frame(width: thickness, height: length)
        }
        .frame(width: length, height: length, alignment: .topLeading)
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
