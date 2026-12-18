import Foundation

struct Track: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var artist: String
    var album: String
    var duration: TimeInterval
    var fileName: String
    var dateAdded: Date = Date()
    var appleMusicPersistentID: UInt64? = nil

    var displayDuration: String {
        guard duration.isFinite && duration > 0 else { return "--:--" }
        let seconds = Int(duration)
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
