import SwiftUI
import AppKit
import EmulatorDomain

/// Displays a game's cover art, falling back to a console-tinted placeholder with the
/// title initials when no cover is available. Images are loaded lazily off the main
/// thread and cached by URL.
struct CoverImageView: View {
    let coverURL: URL?
    let game: Game

    @StateObject private var loader = ImageLoader()

    var body: some View {
        ZStack {
            if let image = loader.image {
                Image(nsImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                placeholder
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .task(id: coverURL) {
            await loader.load(coverURL)
        }
    }

    private var placeholder: some View {
        ZStack {
            LinearGradient(
                colors: [Color.accentColor.opacity(0.45), Color.black.opacity(0.55)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            VStack(spacing: 6) {
                Image(systemName: game.console.symbolName)
                    .font(.system(size: 28, weight: .semibold))
                Text(initials)
                    .font(.headline)
                    .lineLimit(1)
            }
            .foregroundStyle(.white.opacity(0.9))
            .padding(8)
        }
    }

    private var initials: String {
        let words = game.title.split(separator: " ").prefix(2)
        let letters = words.compactMap { $0.first }.map(String.init)
        return letters.joined().uppercased()
    }
}

/// Minimal async image loader for local cover files, with a shared in-memory cache.
@MainActor
private final class ImageLoader: ObservableObject {
    @Published var image: NSImage?

    private static let cache = NSCache<NSURL, NSImage>()

    func load(_ url: URL?) async {
        guard let url else { image = nil; return }

        if let cached = Self.cache.object(forKey: url as NSURL) {
            image = cached
            return
        }

        let loaded = await Task.detached(priority: .utility) { () -> NSImage? in
            guard let data = try? Data(contentsOf: url) else { return nil }
            return NSImage(data: data)
        }.value

        if let loaded {
            Self.cache.setObject(loaded, forKey: url as NSURL)
        }
        image = loaded
    }
}
