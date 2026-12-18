import SwiftUI
import UniformTypeIdentifiers

struct LibraryView: View {
    @EnvironmentObject private var library: MusicLibrary
    @Binding var showPlayer: Bool
    @State private var showImporter = false
    @State private var query = ""
    private var filtered: [Track] { library.tracks.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || $0.artist.localizedCaseInsensitiveContains(query) || $0.album.localizedCaseInsensitiveContains(query) } }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                HStack(alignment: .center) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("COLLECTION").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(Theme.gold)
                        Text("Library").font(.system(size: 34, weight: .bold, design: .rounded)).tracking(-1)
                    }
                    Spacer()
                    Button { showImporter = true } label: { Image(systemName: "plus").font(.system(size: 16, weight: .semibold)).foregroundStyle(Theme.background).frame(width: 42, height: 42).background(Theme.gradient, in: Circle()) }
                }
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Theme.muted)
                    TextField("Find a song or artist", text: $query).font(.system(size: 14)).tint(Theme.gold)
                }.padding(14).background(Theme.surface, in: RoundedRectangle(cornerRadius: 15))
                HStack(spacing: 10) {
                    stat(value: "\(library.tracks.count)", label: "SONGS", icon: "music.note")
                    stat(value: "\(Set(library.tracks.map(\.artist)).count)", label: "ARTISTS", icon: "person.wave.2")
                    stat(value: totalDuration, label: "TIME", icon: "clock")
                }
                HStack { Text("All songs").font(.system(size: 20, weight: .bold, design: .rounded)); Spacer(); Text("\(filtered.count) TRACKS").font(.system(size: 9, weight: .bold)).tracking(1.2).foregroundStyle(Theme.muted) }
                if filtered.isEmpty {
                    VStack(spacing: 9) { Image(systemName: "music.note").font(.system(size: 26)).foregroundStyle(Theme.gold); Text(query.isEmpty ? "No music yet" : "No matches found").font(.system(size: 14, weight: .semibold)); Text(query.isEmpty ? "Tap + to import songs from Files." : "Try another search.").font(.system(size: 12)).foregroundStyle(Theme.muted) }.frame(maxWidth: .infinity).padding(.vertical, 35).podCard()
                } else {
                    VStack(spacing: 2) {
                        ForEach(filtered) { track in
                            TrackRow(track: track, tracks: filtered, showPlayer: $showPlayer)
                                .contextMenu { Button(role: .destructive) { library.remove(track) } label: { Label("Remove from library", systemImage: "trash") } }
                        }
                    }
                }
            }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 170)
        }
        .fileImporter(isPresented: $showImporter, allowedContentTypes: [.audio], allowsMultipleSelection: true) { result in
            if case .success(let urls) = result { Task { await library.importFiles(urls) } }
        }
    }

    private var totalDuration: String {
        let mins = Int(library.tracks.reduce(0) { $0 + $1.duration } / 60)
        return mins >= 60 ? "\(mins / 60)H" : "\(mins)M"
    }
    private func stat(value: String, label: String, icon: String) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Image(systemName: icon).font(.system(size: 13)).foregroundStyle(Theme.gold)
            Text(value).font(.system(size: 19, weight: .bold, design: .rounded))
            Text(label).font(.system(size: 8, weight: .bold)).tracking(1.2).foregroundStyle(Theme.muted)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(13).podCard()
    }
}
