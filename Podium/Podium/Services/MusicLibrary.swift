import Foundation
import AVFoundation
import SwiftUI
import UniformTypeIdentifiers

@MainActor
final class MusicLibrary: ObservableObject {
    @Published private(set) var tracks: [Track] = []
    @Published var importMessage: String?

    private let folderName = "PodiumMusic"
    private let indexName = "library.json"

    init() { load() }

    var musicFolder: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let folder = docs.appendingPathComponent(folderName, isDirectory: true)
        if !FileManager.default.fileExists(atPath: folder.path) {
            try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        }
        return folder
    }

    func url(for track: Track) -> URL { musicFolder.appendingPathComponent(track.fileName) }

    func importFiles(_ urls: [URL]) async {
        var added = 0
        for source in urls {
            let access = source.startAccessingSecurityScopedResource()
            defer { if access { source.stopAccessingSecurityScopedResource() } }
            do {
                let ext = source.pathExtension.isEmpty ? "m4a" : source.pathExtension
                let destination = musicFolder.appendingPathComponent("\(UUID().uuidString).\(ext)")
                try FileManager.default.copyItem(at: source, to: destination)
                let asset = AVURLAsset(url: destination)
                let duration = try await asset.load(.duration).seconds
                let metadata = try await asset.load(.commonMetadata)
                func value(_ key: AVMetadataKey) async -> String? {
                    guard let item = metadata.first(where: { $0.commonKey == key }) else { return nil }
                    return try? await item.load(.stringValue)
                }
                let title = await value(.commonKeyTitle) ?? source.deletingPathExtension().lastPathComponent
                let artist = await value(.commonKeyArtist) ?? "Unknown Artist"
                let album = await value(.commonKeyAlbumName) ?? "Unknown Album"
                tracks.append(Track(title: title, artist: artist, album: album, duration: duration.isFinite ? duration : 0, fileName: destination.lastPathComponent))
                added += 1
            } catch {
                importMessage = "Couldn't import \(source.lastPathComponent): \(error.localizedDescription)"
            }
        }
        tracks.sort { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        save()
        if added > 0 { importMessage = "Added \(added) \(added == 1 ? "song" : "songs") to your library." }
    }

    func remove(_ track: Track) {
        try? FileManager.default.removeItem(at: url(for: track))
        tracks.removeAll { $0.id == track.id }
        save()
    }

    private var indexURL: URL { musicFolder.appendingPathComponent(indexName) }
    private func load() {
        guard let data = try? Data(contentsOf: indexURL), let saved = try? JSONDecoder().decode([Track].self, from: data) else { return }
        tracks = saved.filter { FileManager.default.fileExists(atPath: url(for: $0).path) }
    }
    private func save() {
        guard let data = try? JSONEncoder().encode(tracks) else { return }
        try? data.write(to: indexURL, options: .atomic)
    }
}
