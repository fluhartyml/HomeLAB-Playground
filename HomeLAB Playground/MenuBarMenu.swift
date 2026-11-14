#if os(macOS)
//
//  MenuBarMenu.swift
//  HomeLAB Playground
//
//  The house in the menu bar: what this Mac is doing, and a way back to the window.
//

import AppKit
import SwiftUI

// REM  His word 2026-11-14: "can home lab playground run in the menubar? use a home glyph". The house sits in the
// REM  menu bar while the app runs, so the app keeps working with its window closed and is one click away.
// REM  The window and the Dock icon stay; this is an extra way in, not a replacement.
// REM  Every row is real: the role, what it's doing now, Open, Settings, Quit. No placeholder rows (his rule).
struct MenuBarMenu: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        Text(roleLine)
        if let status = statusLine { Text(status) }
        Divider()
        Button("Open HomeLAB Playground") {
            NSApp.activate()
            if let window = NSApp.windows.first(where: { $0.canBecomeMain }) {
                window.makeKeyAndOrderFront(nil)
            } else {
                openWindow(id: HomeLABPlaygroundApp.mainWindowID)
            }
        }
        .keyboardShortcut("o")
        SettingsLink { Text("Settings…") }
            .keyboardShortcut(",")
        Divider()
        Button("Quit HomeLAB Playground") { NSApp.terminate(nil) }
            .keyboardShortcut("q")
    }

    private var roleLine: String {
        guard let role = AppRole.current else { return "This Mac’s role isn’t set yet" }
        return "This Mac: \(role.title)"
    }

    /// One line on what's happening now, in the role's own terms.
    private var statusLine: String? {
        switch AppRole.current {
        case .download:
            let left = DownloadQueue.shared.items.filter { $0.state != .done }.count
            return left == 0 ? "Nothing to download" : "\(left) still to download"
        case .send:
            switch DownloaderLink.shared.status {
            case .connected(let name): return "Connected to \(name)"
            case .connecting(let name): return "Connecting to \(name)…"
            case .looking: return "Looking for the downloading Mac…"
            case .choosing: return "More than one downloading Mac. Open the window to pick one."
            case .blocked(let why): return why
            case .off: return nil
            }
        case nil:
            return nil
        }
    }
}
#endif
