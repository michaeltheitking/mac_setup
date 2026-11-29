import AppKit
import AVFoundation
import ImageIO
import UniformTypeIdentifiers

struct SetupError: LocalizedError {
    let errorDescription: String?

    init(_ message: String) {
        errorDescription = message
    }
}

let files = FileManager.default
let home = files.homeDirectoryForCurrentUser
let storage = home.appendingPathComponent("Library/Application Support/mac_setup", isDirectory: true)

@MainActor
func setWallpaper() async throws {
    let screens = NSScreen.screens
    guard !screens.isEmpty else { throw SetupError("No macOS desktop display is available.") }

    let image = storage.appendingPathComponent("Golden Gate Dark.jpg")
    if !files.fileExists(atPath: image.path) {
        // The GG_DM_H asset in Apple's built-in Wallpaper Aerials manifest.
        let source = URL(string: "https://sylvan.apple.com/itunes-assets/Aerials116/v4/cb/5b/50/cb5b5035-6701-619f-9065-3d7d0e5fbef4/GG_DM_H_v062_240fps-TSA.mov")!
        let generator = AVAssetImageGenerator(asset: AVURLAsset(url: source))
        let frame = try await generator.image(at: .zero).image
        let bytes = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(bytes, UTType.jpeg.identifier as CFString, 1, nil) else {
            throw SetupError("Could not create the Golden Gate Dark image.")
        }
        CGImageDestinationAddImage(destination, frame, nil)
        guard CGImageDestinationFinalize(destination) else {
            throw SetupError("Could not encode the Golden Gate Dark image.")
        }
        try (bytes as Data).write(to: image, options: .atomic)
    }

    let workspace = NSWorkspace.shared
    for screen in screens {
        try workspace.setDesktopImageURL(image, for: screen, options: [
            .imageScaling: NSImageScaling.scaleProportionallyUpOrDown.rawValue,
            .allowClipping: true,
        ])
    }
    guard screens.allSatisfy({ workspace.desktopImageURL(for: $0)?.standardizedFileURL == image.standardizedFileURL }) else {
        throw SetupError("macOS did not confirm the wallpaper on every connected display.")
    }
}

func setDock() throws {
    let appNames = ["Microsoft Edge Beta", "Messages", "ChatGPT", "Ghostty", "Claude"]
    let appFolders = [
        URL(fileURLWithPath: "/System/Applications"),
        URL(fileURLWithPath: "/Applications"),
        home.appendingPathComponent("Applications"),
    ]
    let tiles: [[String: Any]] = try appNames.map { name in
        for folder in appFolders {
            let app = folder.appendingPathComponent("\(name).app", isDirectory: true)
            guard let bundleID = Bundle(url: app)?.bundleIdentifier else { continue }
            return [
                "tile-type": "file-tile",
                "tile-data": [
                    "bundle-identifier": bundleID,
                    "file-label": name,
                    "file-type": 41,
                    "file-data": ["_CFURLString": app.absoluteString, "_CFURLStringType": 15],
                ],
            ]
        }
        throw SetupError("Install \(name) before configuring the Dock.")
    }

    let domain = "com.apple.dock" as CFString
    let preferences: [String: Any] = ["orientation": "left", "persistent-apps": tiles, "show-recents": false]
    CFPreferencesSetMultiple(preferences as CFDictionary, nil, domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    guard CFPreferencesSynchronize(domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost) else {
        throw SetupError("macOS could not save the Dock preferences.")
    }
    let keys = Array(preferences.keys) as CFArray
    let saved = CFPreferencesCopyMultiple(keys, domain, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
    guard CFEqual(saved, preferences as CFDictionary) else {
        throw SetupError("macOS did not confirm the Dock preferences.")
    }

    if !NSRunningApplication.runningApplications(withBundleIdentifier: "com.apple.dock").isEmpty {
        let restart = Process()
        restart.executableURL = URL(fileURLWithPath: "/usr/bin/killall")
        restart.arguments = ["-u", NSUserName(), "Dock"]
        try restart.run()
        restart.waitUntilExit()
        guard restart.terminationStatus == 0 else { throw SetupError("Could not reload the Dock.") }
    }
}

do {
    let setting = CommandLine.arguments.dropFirst().first
    guard let setting, setting == "wallpaper" || setting == "dock" else {
        throw SetupError("Usage: swift set-mac-desktop.swift wallpaper|dock")
    }
    let marker = storage.appendingPathComponent("\(setting)-configured")
    if files.fileExists(atPath: marker.path) {
        print("Mac \(setting) setup already ran for this user.")
    } else {
        try files.createDirectory(at: storage, withIntermediateDirectories: true)
        if setting == "wallpaper" {
            try await setWallpaper()
        } else {
            try setDock()
        }
        try Data().write(to: marker, options: .atomic)
        print("Mac \(setting) setup complete.")
    }
} catch {
    FileHandle.standardError.write(Data("\(error.localizedDescription)\n".utf8))
    exit(1)
}
