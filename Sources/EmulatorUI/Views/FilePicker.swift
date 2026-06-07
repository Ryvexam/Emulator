import Foundation
import EmulatorDomain

#if canImport(AppKit)
import AppKit
import UniformTypeIdentifiers

/// Thin wrappers around `NSOpenPanel` for picking ROMs and cover images.
enum FilePicker {
    /// Presents an open panel for ROM files of every supported console.
    static func pickROMs() -> [URL] {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.title = "Add Games"
        panel.prompt = "Add"
        panel.allowedContentTypes = romContentTypes()
        return panel.runModal() == .OK ? panel.urls : []
    }

    /// Presents an open panel for a single image file.
    static func pickImage() -> URL? {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.image]
        panel.title = "Choose Cover"
        return panel.runModal() == .OK ? panel.url : nil
    }

    /// Builds `UTType`s from the known ROM extensions so the panel filters sensibly while
    /// still allowing every extension we recognize.
    private static func romContentTypes() -> [UTType] {
        let extensions = Set(Console.allCases.flatMap(\.fileExtensions))
        let byExtension = extensions.compactMap { UTType(filenameExtension: $0) }
        return byExtension.isEmpty ? [.data] : byExtension + [.data]
    }
}
#endif
