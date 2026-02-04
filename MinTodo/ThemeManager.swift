import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (1, 1, 1, 0)
        }
        self.init(
            .sRGB,
            red: Double(r)/255,
            green: Double(g)/255,
            blue: Double(b)/255,
            opacity: Double(a)/255)
    }
}

class ThemeManager: ObservableObject {
    @AppStorage("isDarkMode")
    var isDarkMode: Bool = true
    var background: Color { isDarkMode ? Color(hex: "121212") : Color.white }
    var card: Color { isDarkMode ? Color(hex: "363636") : Color(hex: "F5F5F5") }
    var text: Color { isDarkMode ? .white : .black }
    var secondaryText: Color { isDarkMode ? .gray : .gray }
    var inputField: Color { isDarkMode ? Color(hex: "1D1D1D") : Color(hex: "E8E8E8") }
    let accent = Color(hex: "8875FF")
    let red = Color(hex: "FF4949")
}
