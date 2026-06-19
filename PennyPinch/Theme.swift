import SwiftUI

enum Sol {
    static let base03 = Color(hex: "002b36")  // main background
    static let base02 = Color(hex: "073642")  // separators, input fields
    static let base01 = Color(hex: "586e75")  // secondary text
    static let base1  = Color(hex: "93a1a1")  // primary text
    static let yellow = Color(hex: "b58900")
    static let red    = Color(hex: "dc322f")
    static let cyan   = Color(hex: "2aa198")
    static let green  = Color(hex: "859900")
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255
        let g = Double((int >> 8) & 0xFF) / 255
        let b = Double(int & 0xFF) / 255
        self.init(red: r, green: g, blue: b)
    }
}
