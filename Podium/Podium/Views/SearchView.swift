import SwiftUI
import MediaPlayer

struct SearchView: View {
    @EnvironmentObject private var library: MusicLibrary
    @EnvironmentObject private var player: MusicPlayer
    @Binding var showPlayer: Bool
    @State private var query = ""
    @State private var showAppleMusicPicker = false
    @State private var appleMusicAlert = false
    @State private var appleMusicAlertMessage = ""
    private var results: [Track] { library.tracks.filter { query.isEmpty || $0.title.localizedCaseInsensitiveContains(query) || $0.artist.localizedCaseInsensitiveContains(query) || $0.album.localizedCaseInsensitiveContains(query) } }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 23) {
                VStack(alignment: .leading, spacing: 5) {
                    Text("DISCOVER YOUR COLLECTION").font(.system(size: 10, weight: .bold)).tracking(2).foregroundStyle(Theme.gold)
                    Text("Search").font(.system(size: 34, weight: .bold, design: .rounded)).tracking(-1)
                }
                HStack(spacing: 11) {
                    Image(systemName: "magnifyingglass").foregroundStyle(Theme.gold)
                    TextField("Songs, artists, albums", text: $query).font(.system(size: 15)).tint(Theme.gold).autocorrectionDisabled()
                    if !query.isEmpty { Button { query = "" } label: { Image(systemName: "xmark.circle.fill").foregroundStyle(Theme.muted) } }
                }.padding(16).background(Theme.surface, in: RoundedRectangle(cornerRadius: 17)).overlay(RoundedRectangle(cornerRadius: 17).stroke(Theme.line, lineWidth: 1))
                Button(action: openAppleMusic) {
                    HStack(spacing: 13) {
                        Image(systemName: "applelogo").font(.system(size: 21, weight: .medium)).foregroundStyle(Theme.gold)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("Apple Music Library").font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
                            Text("Choose songs from your Music app library").font(.system(size: 10)).foregroundStyle(Theme.muted)
                        }
                        Spacer()
                        Image(systemName: "arrow.up.right").font(.system(size: 12, weight: .semibold)).foregroundStyle(Theme.gold)
                    }.padding(15).background(Theme.surface, in: RoundedRectangle(cornerRadius: 17)).overlay(RoundedRectangle(cornerRadius: 17).stroke(Theme.line, lineWidth: 1))
                }.buttonStyle(.plain)
                if query.isEmpty {
                    Text("Browse your music").font(.system(size: 20, weight: .bold, design: .rounded))
                    HStack(spacing: 12) {
                        browseTile(title: "Songs", subtitle: "Every track, one place", icon: "music.note.list", color: Theme.gold)
                        browseTile(title: "Artists", subtitle: "The voices you love", icon: "person.crop.square", color: Theme.amber)
                    }
                    Text("Recently added").font(.system(size: 20, weight: .bold, design: .rounded))
                    if library.tracks.isEmpty { Text("Import music to start exploring your collection.").font(.system(size: 12)).foregroundStyle(Theme.muted).padding(.vertical, 15) }
                    else { ForEach(library.tracks.sorted { $0.dateAdded > $1.dateAdded }.prefix(8)) { track in TrackRow(track: track, tracks: library.tracks, showPlayer: $showPlayer) } }
                } else {
                    Text("\(results.count) RESULTS").font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(Theme.muted)
                    ForEach(results) { track in TrackRow(track: track, tracks: results, showPlayer: $showPlayer) }
                    if results.isEmpty { Text("Nothing found. Try a different title or artist.").font(.system(size: 13)).foregroundStyle(Theme.muted).padding(.vertical, 24) }
                }
            }.padding(.horizontal, 20).padding(.top, 16).padding(.bottom, 170)
        }
        .sheet(isPresented: $showAppleMusicPicker) {
            AppleMusicPicker { collection in
                player.playAppleMusic(collection)
                showAppleMusicPicker = false
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { showPlayer = true }
            }
            .ignoresSafeArea()
        }
        .alert("Apple Music Access", isPresented: $appleMusicAlert) {
            Button("OK", role: .cancel) {}
        } message: { Text(appleMusicAlertMessage) }
    }

    private func openAppleMusic() {
        switch MPMediaLibrary.authorizationStatus() {
        case .authorized:
            showAppleMusicPicker = true
        case .notDetermined:
            MPMediaLibrary.requestAuthorization { status in
                DispatchQueue.main.async {
                    if status == .authorized { showAppleMusicPicker = true }
                    else { appleMusicAlertMessage = "Allow Podium to access your media library in Settings to choose music."; appleMusicAlert = true }
                }
            }
        default:
            appleMusicAlertMessage = "Podium doesn't have access to your media library. Open Settings → Privacy & Security → Media & Apple Music and allow access."
            appleMusicAlert = true
        }
    }

    private func browseTile(title: String, subtitle: String, icon: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Image(systemName: icon).font(.system(size: 20)).foregroundStyle(color)
            VStack(alignment: .leading, spacing: 3) { Text(title).font(.system(size: 14, weight: .bold)); Text(subtitle).font(.system(size: 10)).foregroundStyle(Theme.muted) }
        }.frame(maxWidth: .infinity, minHeight: 108, alignment: .leading).padding(15).podCard()
    }
}

private struct AppleMusicPicker: UIViewControllerRepresentable {
    let onPick: (MPMediaItemCollection) -> Void

    func makeUIViewController(context: Context) -> MPMediaPickerController {
        let picker = MPMediaPickerController(mediaTypes: .music)
        picker.delegate = context.coordinator
        picker.allowsPickingMultipleItems = true
        picker.showsCloudItems = true
        picker.prompt = "Choose songs to play in Podium"
        return picker
    }

    func updateUIViewController(_ uiViewController: MPMediaPickerController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(onPick: onPick) }

    final class Coordinator: NSObject, MPMediaPickerControllerDelegate {
        let onPick: (MPMediaItemCollection) -> Void
        init(onPick: @escaping (MPMediaItemCollection) -> Void) { self.onPick = onPick }
        func mediaPicker(_ mediaPicker: MPMediaPickerController, didPickMediaItems mediaItemCollection: MPMediaItemCollection) {
            onPick(mediaItemCollection)
        }
        func mediaPickerDidCancel(_ mediaPicker: MPMediaPickerController) {
            mediaPicker.dismiss(animated: true)
        }
    }
}
