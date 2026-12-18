import SwiftUI

struct TrackRow: View {
    @EnvironmentObject private var player: MusicPlayer
    let track: Track
    let tracks: [Track]
    @Binding var showPlayer: Bool

    var body: some View {
        Button {
            player.play(track, from: tracks)
            showPlayer = true
        } label: {
            HStack(spacing: 12) {
                ArtworkView(title: track.title, size: 48)
                VStack(alignment: .leading, spacing: 4) {
                    Text(track.title).font(.system(size: 13, weight: .semibold)).foregroundStyle(player.currentTrack?.id == track.id ? Theme.gold : .white).lineLimit(1)
                    Text(track.artist).font(.system(size: 11)).foregroundStyle(Theme.muted).lineLimit(1)
                }
                Spacer(minLength: 4)
                if player.currentTrack?.id == track.id && player.isPlaying {
                    Image(systemName: "waveform").font(.system(size: 14, weight: .semibold)).foregroundStyle(Theme.gold)
                } else {
                    Text(track.displayDuration).font(.system(size: 10, design: .rounded).monospacedDigit()).foregroundStyle(Theme.muted)
                }
                Menu {
                    Button("Play next", systemImage: "text.insert") { player.play(track, from: tracks) }
                } label: { Image(systemName: "ellipsis").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.muted).frame(width: 28, height: 38) }
            }
            .padding(.vertical, 7)
            .contentShape(Rectangle())
        }.buttonStyle(.plain)
    }
}
