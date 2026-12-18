import SwiftUI

struct ArtworkView: View {
    var title: String
    var size: CGFloat = 58
    var image: UIImage? = nil

    var body: some View {
        ZStack {
            if let image {
                Image(uiImage: image).resizable().scaledToFill()
            } else {
                LinearGradient(colors: [Theme.elevated, Color(red: 0.20, green: 0.15, blue: 0.10)], startPoint: .topLeading, endPoint: .bottomTrailing)
                Circle().fill(Theme.gold.opacity(0.15)).frame(width: size * 0.72).blur(radius: 12).offset(x: size * 0.22, y: -size * 0.2)
                Image(systemName: "waveform").font(.system(size: size * 0.34, weight: .medium)).foregroundStyle(Theme.gold.gradient)
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: size * 0.19, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: size * 0.19, style: .continuous).stroke(Color.white.opacity(0.08), lineWidth: 1))
    }
}
