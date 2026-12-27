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
                        .background(CyberTheme.obsidian)
                }

                ocrPanel
            }
            .background(CyberTheme.obsidian)
            .navigationTitle("框選商品")
            .navigationBarTitleDisplayMode(.inline)
            .cyberScreenChrome()
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("返回") { appState.route = .home }
                        .frame(minHeight: CyberTheme.minTouch)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("重新辨識") {
                        Task { await recognize() }
                    }
                    .disabled(isRecognizing)
                    .frame(minHeight: CyberTheme.minTouch)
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
                CyberCatAvatar(size: 32)
                VStack(alignment: .leading, spacing: 2) {
                    Text("雷達貓鎖定關鍵字")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(CyberTheme.textPrimary)
                    CyberTelemetryLabel(text: isRecognizing ? "SCANNING" : "LOCK ACQUIRED", color: isRecognizing ? CyberTheme.amber : CyberTheme.lime)
                }
                Spacer()
                if isRecognizing {
                    ProgressView()
                        .tint(CyberTheme.cyan)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(CyberTheme.slateRaised, in: Capsule())
            .overlay(Capsule().stroke(CyberTheme.cyan.opacity(0.45), lineWidth: 1))

            if keywords.isEmpty && !isRecognizing {
                Text(ocrText.isEmpty ? "尚未辨識到商品文字，可直接手動輸入。" : "已過濾介面雜訊，請選擇或修改搜尋詞。")
                    .font(.caption)
                    .foregroundStyle(CyberTheme.textSecondary)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(keywords, id: \.self) { keyword in
                        Button(keyword) {
                            searchText = keyword
                        }
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(searchText == keyword ? CyberTheme.obsidian : CyberTheme.textPrimary)
                        .padding(.horizontal, 12)
                        .frame(minHeight: CyberTheme.minTouch)
                        .background(
                            searchText == keyword ? CyberTheme.cyan : CyberTheme.slateRaised,
                            in: Capsule()
                        )
                        .overlay(
                            Capsule().stroke(CyberTheme.cyan.opacity(searchText == keyword ? 0 : 0.7), lineWidth: 1)
                        )
                    }
                }
            }

            TextField("搜尋商品關鍵字", text: $searchText)
                .textFieldStyle(.plain)
                .foregroundStyle(CyberTheme.textPrimary)
                .padding(.horizontal, 12)
                .frame(minHeight: CyberTheme.minTouch)
                .background(CyberTheme.slate, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(CyberTheme.cyan.opacity(0.55), lineWidth: 1)
                )
                .accessibilityIdentifier("searchField")

            Button {
                startCompare()
            } label: {
                Text("開始四平台比價")
            }
            .buttonStyle(CyberPrimaryButtonStyle())
            .disabled(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            .opacity(searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.45 : 1)
            .accessibilityIdentifier("startCompareButton")
        }
        .padding(16)
        .background(CyberTheme.slate)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(CyberTheme.cyan.opacity(0.35))
                .frame(height: 1)
        }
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var scanOffset: CGFloat = 0

    var body: some View {
        GeometryReader { proxy in
            let imageFrame = fittedRect(for: image.size, in: proxy.size)
            ZStack {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: proxy.size.width, height: proxy.size.height)

                Color.black.opacity(0.55)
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

                scanBar(in: imageFrame)

                ForEach(CropHandle.allCases, id: \.self) { handle in
                    handleView
                        .position(handle.position(in: viewRect(for: cropRect, imageFrame: imageFrame)))
                        .gesture(resizeGesture(handle: handle, imageFrame: imageFrame))
                }
            }
        }
    }

    private var handleView: some View {
        Circle()
            .fill(CyberTheme.obsidian)
            .frame(width: 18, height: 18)
            .overlay(Circle().stroke(CyberTheme.cyan, lineWidth: 2))
            .frame(width: CyberTheme.minTouch, height: CyberTheme.minTouch)
            .contentShape(Rectangle())
    }

    private func cropOverlay(in imageFrame: CGRect) -> some View {
        let rect = viewRect(for: cropRect, imageFrame: imageFrame)
        return ZStack {
            Rectangle()
                .stroke(CyberTheme.cyan.opacity(0.45), lineWidth: 1)
            CropReticleCorners()
        }
        .frame(width: rect.width, height: rect.height)
        .position(x: rect.midX, y: rect.midY)
    }

    private func scanBar(in imageFrame: CGRect) -> some View {
        let rect = viewRect(for: cropRect, imageFrame: imageFrame)
        return Rectangle()
            .fill(
                LinearGradient(
                    colors: [.clear, CyberTheme.cyan.opacity(0.85), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(width: rect.width, height: 2)
            .shadow(color: CyberTheme.cyan.opacity(0.7), radius: 6)
            .position(x: rect.midX, y: rect.minY + max(scanOffset, 0) * rect.height)
            .allowsHitTesting(false)
            .onAppear {
                guard !reduceMotion else {
                    scanOffset = 0.5
                    return
                }
                withAnimation(.linear(duration: 1.8).repeatForever(autoreverses: true)) {
                    scanOffset = 1
                }
            }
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

private struct CropReticleCorners: View {
    private let length: CGFloat = 24
    private let thickness: CGFloat = 3

    var body: some View {
        ZStack {
            bracket.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            bracket.rotationEffect(.degrees(90)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
            bracket.rotationEffect(.degrees(-90)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            bracket.rotationEffect(.degrees(180)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing)
        }
        .allowsHitTesting(false)
    }

    private var bracket: some View {
        ZStack(alignment: .topLeading) {
            Rectangle()
                .fill(CyberTheme.cyan)
                .frame(width: length, height: thickness)
            Rectangle()
                .fill(CyberTheme.cyan)
                .frame(width: thickness, height: length)
        }
        .frame(width: length, height: length, alignment: .topLeading)
        .shadow(color: CyberTheme.cyan.opacity(0.9), radius: 4)
    }
}

private enum CropHandle: CaseIterable {
    case topLeft, topRight, bottomLeft, bottomRight

    func position(in rect: CGRect) -> CGPoint {
        let outset: CGFloat = 10
        switch self {
        case .topLeft: return CGPoint(x: rect.minX - outset, y: rect.minY - outset)
        case .topRight: return CGPoint(x: rect.maxX + outset, y: rect.minY - outset)
        case .bottomLeft: return CGPoint(x: rect.minX - outset, y: rect.maxY + outset)
        case .bottomRight: return CGPoint(x: rect.maxX + outset, y: rect.maxY + outset)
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
