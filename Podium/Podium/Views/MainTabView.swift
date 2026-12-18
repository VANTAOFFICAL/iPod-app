import SwiftUI
import UniformTypeIdentifiers

struct MainTabView: View {
    @EnvironmentObject private var library: MusicLibrary
    @EnvironmentObject private var player: MusicPlayer
    @State private var selectedTab = 0
    @State private var showPlayer = false

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.background.ignoresSafeArea()
            Group {
                switch selectedTab {
                case 0: ListenView(showPlayer: $showPlayer)
                case 1: LibraryView(showPlayer: $showPlayer)
                default: SearchView(showPlayer: $showPlayer)
                }
            }
            VStack(spacing: 0) {
                if player.currentTrack != nil {
                    MiniPlayer(showPlayer: $showPlayer)
                        .padding(.horizontal, 16)
                        .padding(.bottom, 10)
                }
                HStack(spacing: 0) {
                    tab("waveform", title: "Listen", index: 0)
                    tab("square.stack", title: "Library", index: 1)
                    tab("magnifyingglass", title: "Search", index: 2)
                }
                .padding(.top, 11).padding(.bottom, 8)
                .background(.ultraThinMaterial)
                .overlay(alignment: .top) { Rectangle().fill(Theme.line).frame(height: 1) }
            }
        }
        .sheet(isPresented: $showPlayer) { NowPlayingView().environmentObject(player).presentationDetents([.large]).presentationDragIndicator(.visible) }
    }

    private func tab(_ icon: String, title: String, index: Int) -> some View {
        Button { withAnimation(.spring(response: 0.32, dampingFraction: 0.82)) { selectedTab = index } } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 19, weight: selectedTab == index ? .semibold : .regular))
                Text(title).font(.system(size: 10, weight: selectedTab == index ? .semibold : .medium))
            }
            .foregroundStyle(selectedTab == index ? Theme.gold : Theme.muted)
            .frame(maxWidth: .infinity)
        }.buttonStyle(.plain)
    }
}

struct MiniPlayer: View {
    @EnvironmentObject private var player: MusicPlayer
    @Binding var showPlayer: Bool
    var body: some View {
        HStack(spacing: 11) {
            Group {
                if let artwork = player.currentArtwork {
                    Image(uiImage: artwork).resizable().scaledToFill().frame(width: 42, height: 42).clipShape(RoundedRectangle(cornerRadius: 9))
                } else {
                    ArtworkView(title: player.currentTrack?.title ?? "", size: 42)
                }
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(player.currentTrack?.title ?? "Not Playing").font(.system(size: 13, weight: .semibold)).lineLimit(1)
                Text(player.currentTrack?.artist ?? "").font(.system(size: 11)).foregroundStyle(Theme.muted).lineLimit(1)
            }
            Spacer(minLength: 4)
            Button { player.previous() } label: { Image(systemName: "backward.end.fill").font(.system(size: 15)) }.buttonStyle(.plain)
            Button { player.togglePlayback() } label: { Image(systemName: player.isPlaying ? "pause.fill" : "play.fill").font(.system(size: 20, weight: .semibold)).frame(width: 34, height: 34) }.buttonStyle(.plain)
            Button { player.next() } label: { Image(systemName: "forward.end.fill").font(.system(size: 15)) }.buttonStyle(.plain)
        }
        .foregroundStyle(.white)
        .padding(.horizontal, 11).padding(.vertical, 9)
        .background(Theme.elevated, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 17).stroke(Theme.line, lineWidth: 1))
        .contentShape(Rectangle()).onTapGesture { showPlayer = true }
    }
}
