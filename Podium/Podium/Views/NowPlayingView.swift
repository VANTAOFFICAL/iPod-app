import SwiftUI

struct NowPlayingView: View {
    @EnvironmentObject private var player: MusicPlayer
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()
            RadialGradient(colors: [Theme.gold.opacity(0.13), .clear], center: .init(x: 0.5, y: 0.28), startRadius: 20, endRadius: 360).ignoresSafeArea()
            VStack(spacing: 0) {
                HStack {
                    Button { dismiss() } label: { Image(systemName: "chevron.down").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.muted).frame(width: 42, height: 42).background(Theme.surface, in: Circle()) }
                    Spacer()
                    VStack(spacing: 3) { Text("NOW PLAYING").font(.system(size: 9, weight: .bold)).tracking(2).foregroundStyle(Theme.gold); Text(player.currentTrack?.appleMusicPersistentID == nil ? "From your library" : "Apple Music").font(.system(size: 11)).foregroundStyle(Theme.muted) }
                    Spacer()
                    Menu { Button("Repeat: Off") { player.repeatMode = 0 }; Button("Repeat: All") { player.repeatMode = 1 }; Button("Repeat: One") { player.repeatMode = 2 }; Button(player.shuffle ? "Turn shuffle off" : "Turn shuffle on", systemImage: "shuffle") { player.shuffle.toggle() } } label: { Image(systemName: "ellipsis").font(.system(size: 17, weight: .semibold)).foregroundStyle(Theme.muted).frame(width: 42, height: 42).background(Theme.surface, in: Circle()) }
                }.padding(.horizontal, 22).padding(.top, 12)
                Spacer(minLength: 22)
                ZStack {
                    RoundedRectangle(cornerRadius: 34).fill(LinearGradient(colors: [Color(red: 0.18, green: 0.14, blue: 0.09), Color(red: 0.07, green: 0.08, blue: 0.09)], startPoint: .topLeading, endPoint: .bottomTrailing))
                    Circle().stroke(Theme.gold.opacity(0.13), lineWidth: 1).padding(28)
                    Circle().stroke(Theme.gold.opacity(0.10), lineWidth: 1).padding(55)
                    Circle().fill(Theme.gold.opacity(0.10)).frame(width: 170).blur(radius: 35)
                    if let artwork = player.currentArtwork {
                        Image(uiImage: artwork).resizable().scaledToFill().clipShape(RoundedRectangle(cornerRadius: 27, style: .continuous)).padding(8)
                    } else {
                        Image(systemName: "waveform").font(.system(size: 82, weight: .ultraLight)).foregroundStyle(Theme.gradient)
                    }
                }
                .frame(maxWidth: 330).aspectRatio(1, contentMode: .fit)
                .overlay(RoundedRectangle(cornerRadius: 34).stroke(Theme.gold.opacity(0.16), lineWidth: 1))
                Spacer(minLength: 25)
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 7) {
                        Text(player.currentTrack?.title ?? "Nothing playing").font(.system(size: 23, weight: .bold, design: .rounded)).tracking(-0.5).lineLimit(1)
                        Text(player.currentTrack?.artist ?? "Choose a song from your library").font(.system(size: 14)).foregroundStyle(Theme.muted).lineLimit(1)
                        Text(player.currentTrack?.album ?? "").font(.system(size: 11)).foregroundStyle(Theme.muted.opacity(0.7)).lineLimit(1)
                    }
                    Spacer()
                    Image(systemName: "waveform.path").font(.system(size: 21)).foregroundStyle(Theme.gold)
                }.padding(.horizontal, 25)
                VStack(spacing: 8) {
                    Slider(value: Binding(get: { min(player.progress, max(player.duration, 0.01)) }, set: { player.seek(to: $0) }), in: 0...max(player.duration, 0.01))
                        .tint(Theme.gold)
                    HStack {
                        Text(time(player.progress)); Spacer(); Text("-\(time(max(0, player.duration - player.progress)))")
                    }.font(.system(size: 10, design: .rounded).monospacedDigit()).foregroundStyle(Theme.muted)
                }.padding(.horizontal, 24).padding(.top, 24)
                HStack(spacing: 0) {
                    Button { player.shuffle.toggle() } label: { Image(systemName: "shuffle").font(.system(size: 17)).foregroundStyle(player.shuffle ? Theme.gold : Theme.muted).frame(maxWidth: .infinity) }
                    Button { player.previous() } label: { Image(systemName: "backward.end.fill").font(.system(size: 25)).foregroundStyle(.white).frame(maxWidth: .infinity) }
                    Button { player.togglePlayback() } label: {
                        Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 25, weight: .bold)).foregroundStyle(Theme.background).frame(width: 72, height: 72).background(Theme.gradient, in: Circle()).shadow(color: Theme.gold.opacity(0.23), radius: 18, y: 7)
                    }
                    Button { player.next() } label: { Image(systemName: "forward.end.fill").font(.system(size: 25)).foregroundStyle(.white).frame(maxWidth: .infinity) }
                    Button { player.repeatMode = (player.repeatMode + 1) % 3 } label: { Image(systemName: player.repeatMode == 2 ? "repeat.1" : "repeat").font(.system(size: 17)).foregroundStyle(player.repeatMode == 0 ? Theme.muted : Theme.gold).frame(maxWidth: .infinity) }
                }.padding(.horizontal, 13).padding(.top, 27)
                Spacer(minLength: 25)
                HStack(spacing: 7) { Image(systemName: "airplay.audio"); Text("Playing from this iPhone") }.font(.system(size: 10, weight: .medium)).foregroundStyle(Theme.muted).padding(.bottom, 18)
            }
        }
    }

    private func time(_ seconds: TimeInterval) -> String {
        guard seconds.isFinite else { return "0:00" }
        let value = max(0, Int(seconds))
        return String(format: "%d:%02d", value / 60, value % 60)
    }
}
