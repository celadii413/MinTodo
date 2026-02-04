import Foundation
import SwiftUI

func colorToHex(_ color: Color) -> String {
    let uiColor = UIColor(color)
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    uiColor.getRed(&r, green: &g, blue: &b, alpha: &a)
    let rgb: Int = (Int)(r*255)<<16 | (Int)(g*255)<<8 | (Int)(b*255)<<0
    return String(format:"#%06x", rgb)
}

struct Category: Identifiable, Codable, Hashable {
    var id = UUID().uuidString
    var name: String
    var icon: String
    var colorHex: String
    var color: Color { Color(hex: colorHex.isEmpty ? "#8875FF" : colorHex) }
    
    static let defaults: [Category] = [
        Category(name: "Grocery", icon: "cart", colorHex: "#CCFF80"),
        Category(name: "Work", icon: "briefcase", colorHex: "#FF9680"),
        Category(name: "Sport", icon: "dumbbell", colorHex: "#80FFFF"),
        Category(name: "Design", icon: "paintbrush", colorHex: "#80FFD9"),
        Category(name: "Home", icon: "house", colorHex: "#FFCC80")
    ]
}

enum TaskPriority: Int, Codable, CaseIterable {
    case low = 1, medium = 2, high = 3
    var title: String {
        switch self {
            case .low: return "Thấp";
            case .medium: return "TB";
            case .high: return "Cao"
        }
    }
    var color: Color {
        switch self {
            case .low: return .green;
            case .medium: return .orange;
            case .high: return .red
        }
    }
    var icon: String {
        "flag.fill"
    }
}

enum RepeatFrequency: String, Codable, CaseIterable {
    case never = "Không lặp lại"
    case daily = "Hàng ngày"
    case weekly = "Hàng tuần"
}

struct TodoItem: Identifiable, Codable {
    var id: String = UUID().uuidString
    var title: String
    var note: String
    var date: Date
    var isCompleted: Bool = false
    var category: Category?
    var priority: TaskPriority = .medium
    var repeatOption: RepeatFrequency = .never
    var repeatEndDate: Date? 
    var userId: String = ""
}
