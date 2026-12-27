import UIKit

enum SampleScreenshotFactory {
    static let demoQuery = "索尼 WH-1000XM5 無線降噪耳機 黑色"

    static func makeDemoScreenshot() -> UIImage {
        let size = CGSize(width: 390, height: 844)
        let renderer = UIGraphicsImageRenderer(size: size)
        return renderer.image { context in
            let cg = context.cgContext
            UIColor(red: 0.97, green: 0.96, blue: 0.95, alpha: 1).setFill()
            cg.fill(CGRect(origin: .zero, size: size))

            drawStatusBar()
            drawHeader()
            drawAuthor()
            drawProductCard()
            drawNoteBody()
            drawEngagementBar()
        }
    }

    static func defaultCropRect(for imageSize: CGSize) -> CGRect {
        CGRect(
            x: imageSize.width * 0.06,
            y: imageSize.height * 0.16,
            width: imageSize.width * 0.88,
            height: imageSize.height * 0.52
        )
    }

    private static func drawStatusBar() {
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.black
        ]
        ("9:41" as NSString).draw(at: CGPoint(x: 24, y: 14), withAttributes: attrs)
        ("小紅書" as NSString).draw(at: CGPoint(x: 168, y: 14), withAttributes: [
            .font: UIFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: UIColor.darkGray
        ])
    }

    private static func drawHeader() {
        UIColor.white.setFill()
        UIBezierPath(rect: CGRect(x: 0, y: 44, width: 390, height: 52)).fill()
        ("關注" as NSString).draw(at: CGPoint(x: 20, y: 60), withAttributes: [
            .font: UIFont.systemFont(ofSize: 15, weight: .medium),
            .foregroundColor: UIColor.gray
        ])
        ("發現" as NSString).draw(at: CGPoint(x: 78, y: 58), withAttributes: [
            .font: UIFont.systemFont(ofSize: 18, weight: .bold),
            .foregroundColor: UIColor.black
        ])
        ("附近" as NSString).draw(at: CGPoint(x: 132, y: 60), withAttributes: [
            .font: UIFont.systemFont(ofSize: 15, weight: .medium),
            .foregroundColor: UIColor.gray
        ])
    }

    private static func drawAuthor() {
        UIColor.white.setFill()
        UIBezierPath(rect: CGRect(x: 0, y: 96, width: 390, height: 56)).fill()
        UIColor(red: 0.91, green: 0.31, blue: 0.22, alpha: 1).setFill()
        UIBezierPath(ovalIn: CGRect(x: 16, y: 108, width: 32, height: 32)).fill()
        ("數碼開箱筆記" as NSString).draw(at: CGPoint(x: 56, y: 108), withAttributes: [
            .font: UIFont.systemFont(ofSize: 14, weight: .semibold),
            .foregroundColor: UIColor.black
        ])
        ("已關注" as NSString).draw(at: CGPoint(x: 310, y: 112), withAttributes: [
            .font: UIFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: UIColor.gray
        ])
    }

    private static func drawProductCard() {
        let card = CGRect(x: 16, y: 164, width: 358, height: 340)
        UIColor.white.setFill()
        UIBezierPath(roundedRect: card, cornerRadius: 18).fill()

        let photo = CGRect(x: 36, y: 184, width: 318, height: 230)
        UIColor(red: 0.12, green: 0.13, blue: 0.16, alpha: 1).setFill()
        UIBezierPath(roundedRect: photo, cornerRadius: 16).fill()

        UIColor(red: 0.18, green: 0.19, blue: 0.23, alpha: 1).setFill()
        UIBezierPath(ovalIn: CGRect(x: 118, y: 214, width: 154, height: 154)).fill()
        UIColor(red: 0.08, green: 0.08, blue: 0.1, alpha: 1).setStroke()
        let band = UIBezierPath()
        band.lineWidth = 14
        band.move(to: CGPoint(x: 132, y: 250))
        band.addQuadCurve(to: CGPoint(x: 258, y: 250), controlPoint: CGPoint(x: 195, y: 188))
        band.stroke()

        UIColor(red: 0.75, green: 0.76, blue: 0.8, alpha: 1).setFill()
        UIBezierPath(roundedRect: CGRect(x: 108, y: 268, width: 42, height: 78), cornerRadius: 16).fill()
        UIBezierPath(roundedRect: CGRect(x: 240, y: 268, width: 42, height: 78), cornerRadius: 16).fill()

        (demoQuery as NSString).draw(in: CGRect(x: 36, y: 426, width: 318, height: 56), withAttributes: [
            .font: UIFont.systemFont(ofSize: 20, weight: .bold),
            .foregroundColor: UIColor.black
        ])
    }

    private static func drawNoteBody() {
        let body = "這副耳機降噪很穩，通勤地鐵幾乎聽不到廣播。想比較淘寶、拼多多、京東同款價差。"
        (body as NSString).draw(in: CGRect(x: 20, y: 520, width: 350, height: 80), withAttributes: [
            .font: UIFont.systemFont(ofSize: 15),
            .foregroundColor: UIColor.darkGray
        ])
        ("#索尼耳機  #降噪耳機  #數碼好物" as NSString).draw(at: CGPoint(x: 20, y: 604), withAttributes: [
            .font: UIFont.systemFont(ofSize: 14, weight: .medium),
            .foregroundColor: UIColor(red: 0.2, green: 0.4, blue: 0.75, alpha: 1)
        ])
    }

    private static func drawEngagementBar() {
        UIColor.white.setFill()
        UIBezierPath(rect: CGRect(x: 0, y: 760, width: 390, height: 84)).fill()
        ("說點什麼..." as NSString).draw(at: CGPoint(x: 20, y: 784), withAttributes: [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: UIColor.lightGray
        ])
        ("點讚 1.2萬" as NSString).draw(at: CGPoint(x: 168, y: 784), withAttributes: [
            .font: UIFont.systemFont(ofSize: 13),
            .foregroundColor: UIColor.gray
        ])
        ("收藏" as NSString).draw(at: CGPoint(x: 268, y: 784), withAttributes: [
            .font: UIFont.systemFont(ofSize: 13),
            .foregroundColor: UIColor.gray
        ])
        ("評論" as NSString).draw(at: CGPoint(x: 322, y: 784), withAttributes: [
            .font: UIFont.systemFont(ofSize: 13),
            .foregroundColor: UIColor.gray
        ])
    }
}
