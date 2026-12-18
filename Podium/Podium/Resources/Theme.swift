import SwiftUI

enum Theme {
    static let background = Color(red: 0.035, green: 0.039, blue: 0.047)
    static let surface = Color(red: 0.075, green: 0.082, blue: 0.094)
    static let elevated = Color(red: 0.105, green: 0.113, blue: 0.125)
    static let gold = Color(red: 0.91, green: 0.69, blue: 0.31)
    static let amber = Color(red: 0.99, green: 0.48, blue: 0.20)
    static let muted = Color(red: 0.55, green: 0.57, blue: 0.61)
    static let line = Color.white.opacity(0.075)
    static let gradient = LinearGradient(colors: [gold, amber], startPoint: .topLeading, endPoint: .bottomTrailing)
}

extension View {
    func podCard() -> some View {
        self.background(Theme.surface, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Theme.line, lineWidth: 1))
    }
}
