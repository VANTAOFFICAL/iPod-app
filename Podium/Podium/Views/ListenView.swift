import SwiftUI
import UniformTypeIdentifiers

struct ListenView: View {
    @EnvironmentObject private var library: MusicLibrary
    @EnvironmentObject private var player: MusicPlayer
    @Binding var showPlayer: Bool
    @State private var showImporter = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 25) {
                header
                featured
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Your rotation").font(.system(size: 22, weight: .bold, design: .rounded))
                        Text("The soundtrack to your day").font(.system(size: 13)).foregroundStyle(Theme.muted)
                    }
                    Spacer()
                    Button("See all") { }
                        .font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.gold)
                }
                if library.tracks.isEmpty { emptyState } else {
                    VStack(spacing: 2) {
                        ForEach(Array(library.tracks.prefix(5))) { track in
                            TrackRow(track: track, tracks: library.tracks, showPlayer: $showPlayer)
                        }
                    }
                }
                importCard
            }
            .padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 170)
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
            if case .success(let urls) = result { Task { await library.importFiles(urls) } }
        }
        .alert("Music Library", isPresented: Binding(get: { library.importMessage != nil }, set: { if !$0 { library.importMessage = nil } })) {
            Button("OK", role: .cancel) { library.importMessage = nil }
        } message: { Text(library.importMessage ?? "") }
    }

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 5) {
                Text("GOOD MORNING").font(.system(size: 10, weight: .bold, design: .rounded)).tracking(2.2).foregroundStyle(Theme.gold)
                Text("Listen").font(.system(size: 34, weight: .bold, design: .rounded)).tracking(-1.1)
            }
            Spacer()
            Button { showImporter = true } label: {
                Image(systemName: "plus").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.gold)
                    .frame(width: 42, height: 42).background(Theme.surface, in: Circle()).overlay(Circle().stroke(Theme.line, lineWidth: 1))
            }
        }
    }

    private var featured: some View {
        ZStack(alignment: .bottomLeading) {
            RoundedRectangle(cornerRadius: 27).fill(LinearGradient(colors: [Color(red: 0.22, green: 0.16, blue: 0.09), Color(red: 0.10, green: 0.09, blue: 0.08), Theme.surface], startPoint: .topLeading, endPoint: .bottomTrailing))
            Circle().stroke(Theme.gold.opacity(0.16), lineWidth: 1).frame(width: 210).offset(x: 210, y: -70)
            Circle().stroke(Theme.gold.opacity(0.12), lineWidth: 1).frame(width: 160).offset(x: 235, y: -50)
            VStack(alignment: .leading, spacing: 12) {
                HStack(spacing: 6) {
                    Image(systemName: "sparkles").foregroundStyle(Theme.gold)
                    Text("MADE FOR YOUR MOMENT").tracking(1.5).foregroundStyle(Theme.gold)
                }.font(.system(size: 9, weight: .bold))
                Text(player.currentTrack?.title ?? "Your music.\nYour moment.")
                    .font(.system(size: 27, weight: .bold, design: .rounded)).tracking(-0.6).lineLimit(2)
                Text(player.currentTrack?.artist ?? "A little something for every mood.")
                    .font(.system(size: 12)).foregroundStyle(.white.opacity(0.62)).lineLimit(1)
                Button {
                    if let track = player.currentTrack { showPlayer = true }
                    else if let first = library.tracks.first { player.play(first, from: library.tracks); showPlayer = true }
                    else { showImporter = true }
                } label: {
                    HStack(spacing: 8) { Image(systemName: "play.fill"); Text(player.currentTrack == nil ? "Start listening" : "Open player") }
                        .font(.system(size: 12, weight: .bold)).foregroundStyle(Theme.background)
                        .padding(.horizontal, 16).padding(.vertical, 11).background(Theme.gradient, in: Capsule())
                }.buttonStyle(.plain)
            }.padding(22)
        }
        .frame(height: 225).clipShape(RoundedRectangle(cornerRadius: 27))
        .overlay(RoundedRectangle(cornerRadius: 27).stroke(Theme.gold.opacity(0.15), lineWidth: 1))
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "music.note.list").font(.system(size: 27)).foregroundStyle(Theme.gold)
            Text("Your library is waiting").font(.system(size: 15, weight: .semibold))
            Text("Import music from the Files app to get started.").font(.system(size: 12)).foregroundStyle(Theme.muted)
        }.frame(maxWidth: .infinity).padding(.vertical, 26).podCard()
    }

    private var importCard: some View {
        Button { showImporter = true } label: {
            HStack(spacing: 13) {
                Image(systemName: "folder.badge.plus").font(.system(size: 19)).foregroundStyle(Theme.gold).frame(width: 42, height: 42).background(Theme.gold.opacity(0.10), in: RoundedRectangle(cornerRadius: 13))
                VStack(alignment: .leading, spacing: 3) {
                    Text("Add your music").font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
                    Text("Import audio files from your device").font(.system(size: 11)).foregroundStyle(Theme.muted)
                }
                Spacer()
                Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.muted)
            }.padding(15).podCard()
        }.buttonStyle(.plain)
    }
}
