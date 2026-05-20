import SwiftUI
import SwiftData

@Model
class Card: Identifiable {
    var id: UUID // Removed @Attribute(.unique) to prevent silent save failures
    var issuer: String
    var cardholderName: String
    var last4: String
    var fullNumber: String
    var expiry: String
    var cvv: String
    var balance: Double
    var colorHexes: [String]
    @Attribute(.externalStorage) var customImageData: Data?
    var isSvgImage: Bool
    var createdAt: Date
    
    init(id: UUID = UUID(), issuer: String, cardholderName: String, last4: String, fullNumber: String, expiry: String, cvv: String, balance: Double, colors: [Color], customImageData: Data? = nil, isSvgImage: Bool = false) {
        self.id = id
        self.issuer = issuer
        self.cardholderName = cardholderName
        self.last4 = last4
        self.fullNumber = fullNumber
        self.expiry = expiry
        self.cvv = cvv
        self.balance = balance
        self.customImageData = customImageData
        self.isSvgImage = isSvgImage
        self.createdAt = Date()
        
        self.colorHexes = colors.map { $0.toHex() }
    }
    
    @Transient var colors: [Color] {
        let mappedColors = colorHexes.map { Color(hex: $0) }
        // Failsafe: LinearGradient crashes if there are less than 2 colors
        return mappedColors.count >= 2 ? mappedColors : [.blue, .purple]
    }
}

// MARK: - Color Hex Conversion Helper
extension Color {
    func toHex() -> String {
        let uiColor = UIColor(self)
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "%02lX%02lX%02lX%02lX", lroundf(Float(r * 255)), lroundf(Float(g * 255)), lroundf(Float(b * 255)), lroundf(Float(a * 255)))
    }

    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (r, g, b, a) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r) / 255, green: Double(g) / 255, blue: Double(b) / 255, opacity: Double(a) / 255)
    }
}
