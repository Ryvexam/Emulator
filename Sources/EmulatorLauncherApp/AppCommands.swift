import SwiftUI

/// Menu-bar commands. Replaces the default New-Item command with library-oriented help.
struct AppCommands: Commands {
    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            // ROM import is initiated from the window toolbar / drag-and-drop; no document
            // "New" concept applies to a library app.
        }
        CommandGroup(after: .help) {
            Link("SameBoy", destination: URL(string: "https://sameboy.github.io")!)
            Link("mGBA", destination: URL(string: "https://mgba.io")!)
            Link("melonDS", destination: URL(string: "https://melonds.kuribo64.net")!)
            Link("Lime3DS", destination: URL(string: "https://lime3ds.github.io")!)
            Link("Dolphin", destination: URL(string: "https://dolphin-emu.org")!)
        }
    }
}
