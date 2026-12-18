# Podium — iOS Music Player

Podium is a native SwiftUI music player for iPhone. It supports importing audio files from Files and selecting music from the user's Music library through Apple's system media picker.

## Apple Music / Music library playback

- Open Search and tap **Apple Music Library**.
- Allow Podium to access Media & Apple Music when iOS asks.
- Select one or more songs from the system picker and tap Done.
- Podium hands the selected queue to `MPMusicPlayerController.systemMusicPlayer`, so playback is handled by Apple's Music app and continues in the background.
- The now-playing screen displays the selected track's title, artist, album, artwork, progress, and playback controls.

This uses Apple's `MediaPlayer` framework (`MPMediaPickerController` + `MPMusicPlayerController`). It selects music available in the user's Music library; it is not a full Apple Music catalog search interface. Apple Music subscription-only tracks still require an active Apple Music subscription, and protected/offline availability is controlled by Apple/iOS.

## Build

1. Open `Podium.xcodeproj` in Xcode on a Mac.
2. Select the Podium app target.
3. Set a unique Bundle Identifier.
4. Select your Apple ID's Personal Team under Signing & Capabilities.
5. Connect your iPhone, select it as the run destination, and press Run.

A free Personal Team can be used for personal on-device development/testing, subject to Apple's free provisioning limits and expiration. A paid Apple Developer Program membership is generally needed for distribution and some capabilities/services; it does not grant Apple Music subscription access.

## Permissions

`NSAppleMusicUsageDescription` is set in `Podium/Info.plist`. iOS asks the user before allowing access to their media library.
