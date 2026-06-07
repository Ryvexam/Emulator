# Emulator Launcher

A native **macOS** emulator launcher built in **SwiftUI** with a clean, modular
**MVVM** architecture and **Swift Package Manager**. It manages a unified game
library across Nintendo handheld and console systems and launches each game with
the appropriate emulator core — an OpenEmu-inspired front-end.

> **Status:** Buildable MVP. The library, import, detection, persistence,
> settings, save-state management and launching layers are complete and unit
> tested. Games are launched through the installed emulator applications
> (SameBoy, mGBA, melonDS, Lime3DS, Dolphin); embedding cores in-process is the
> documented next step (see [Roadmap](#roadmap)).

## Supported systems & cores

| System | Console(s) | Core |
|---|---|---|
| Game Boy / Color | `gameBoy`, `gameBoyColor` | **SameBoy**, **mGBA** |
| Game Boy Advance | `gameBoyAdvance` | **mGBA** |
| Nintendo DS | `nintendoDS` | **melonDS** |
| Nintendo 3DS | `nintendo3DS` | **Lime3DS** |
| GameCube | `gameCube` | **Dolphin** |

The launcher detects each emulator by its macOS bundle identifier and reports
whether it is installed in **Settings → Cores**.

## Features

- **ROM import** via drag-&-drop anywhere in the window, or *Add Games…*
- **Automatic console detection** by file extension, with Game Boy / Color
  header disambiguation
- **Game library** with covers, favorites, play counts and last-played tracking
- **Fast search & filtering** (instant, per-keystroke) and multiple sort orders
- **Save-state management** (catalogued per game & slot, with deletion)
- **Settings**: preferred core per console, fullscreen, appearance, cover size,
  import behaviour
- **Keyboard / controller mapping** model with sensible per-family defaults
- **Local metadata & cover management** — fully offline, JSON + image files
- **Modern UI** — three-column `NavigationSplitView`, OpenEmu-style cover grid
- **Strong error handling** — every failure path returns a typed
  `EmulatorError` with a user-facing message

## Architecture

Layered Swift package with a strict, one-directional dependency graph:

```
EmulatorLauncherApp  (@main App, bootstrap, commands)
        │
        ▼
   EmulatorUI        (SwiftUI views + MVVM view models)
        │
        ▼
 EmulatorServices    (detection, import, library, saves, settings, metadata, launch coordination)
        │
        ▼
  EmulatorCores      (core registry + launcher abstraction)
        │
        ▼
 EmulatorDomain      (pure value types & typed errors — no platform dependencies)
```

- **EmulatorDomain** has *no* Foundation-UI or platform dependencies, so its
  models and the library query/sort logic are unit-testable anywhere.
- **EmulatorServices** is pure logic (no SwiftUI/Combine), making the stores and
  importers fully testable with temporary directories.
- **EmulatorCores** abstracts "running a game" behind `EmulatorLaunching`. The
  default `ExternalApplicationLauncher` opens the ROM with the installed
  emulator app via `NSWorkspace`; an embedded core can conform to the same
  protocol later without touching the UI.
- **EmulatorUI** is the only macOS-only target (AppKit/SwiftUI). View models are
  `@MainActor ObservableObject`s; views are small and stateless.

### MVVM

| View | View Model | Service collaborators |
|---|---|---|
| `RootView` / `LibraryGridView` / `SidebarView` | `LibraryViewModel` | `ROMImporter`, `LibraryStore`, `CoverStore`, `GameLauncher` |
| `GameDetailView` | `GameDetailViewModel` | `SaveStateStore` |
| `SettingsView` | `SettingsViewModel` | `SettingsStore`, `CoreRegistry`, `GameLauncher` |

`AppServices` is the composition root: it builds and wires every service from a
single `AppPaths`. `AppEnvironment` (UI) owns it and vends view models.

## Project tree

```
Emulator/
├── Package.swift
├── README.md
├── Sources/
│   ├── EmulatorDomain/
│   │   ├── Console.swift            # systems, families, extensions
│   │   ├── Game.swift               # library item value type
│   │   ├── GameMetadata.swift
│   │   ├── SaveState.swift          # save states + battery saves
│   │   ├── InputMapping.swift       # actions, bindings, controller profiles
│   │   ├── LibraryQuery.swift       # filter + sort (pure, fast)
│   │   └── EmulatorError.swift      # typed, localized errors
│   ├── EmulatorCores/
│   │   ├── EmulatorCoreDescriptor.swift
│   │   ├── CoreRegistry.swift       # bundled cores + resolution
│   │   ├── EmulatorLaunching.swift  # launch abstraction
│   │   ├── ApplicationLocating.swift# NSWorkspace seam (+ mockable)
│   │   └── ExternalApplicationLauncher.swift
│   ├── EmulatorServices/
│   │   ├── AppPaths.swift           # on-disk layout
│   │   ├── JSONFileStore.swift      # atomic typed JSON persistence
│   │   ├── ConsoleDetector.swift
│   │   ├── ChecksumCalculator.swift # streaming SHA-256
│   │   ├── TitleFormatter.swift     # filename → clean title
│   │   ├── ROMImporter.swift
│   │   ├── LibraryStore.swift
│   │   ├── CoverStore.swift
│   │   ├── SaveStateStore.swift
│   │   ├── AppSettings.swift        # settings + SettingsStore
│   │   ├── InputProfileStore.swift
│   │   ├── GameLauncher.swift       # resolve core + launch + record play
│   │   └── AppServices.swift        # composition root
│   ├── EmulatorUI/
│   │   ├── AppEnvironment.swift
│   │   ├── ViewModels/
│   │   │   ├── LibraryViewModel.swift
│   │   │   ├── GameDetailViewModel.swift
│   │   │   ├── SettingsViewModel.swift
│   │   │   └── AlertContent.swift
│   │   └── Views/
│   │       ├── RootView.swift
│   │       ├── SidebarView.swift
│   │       ├── LibraryGridView.swift
│   │       ├── GameCardView.swift
│   │       ├── CoverImageView.swift
│   │       ├── GameDetailView.swift
│   │       ├── SettingsView.swift
│   │       ├── EmptyLibraryView.swift
│   │       └── FilePicker.swift
│   └── EmulatorLauncherApp/
│       ├── EmulatorLauncherApp.swift
│       ├── AppBootstrap.swift
│       └── AppCommands.swift
└── Tests/
    ├── EmulatorDomainTests/
    │   ├── ConsoleTests.swift
    │   └── LibraryQueryTests.swift
    ├── EmulatorCoresTests/
    │   ├── CoreRegistryTests.swift
    │   └── ExternalApplicationLauncherTests.swift
    └── EmulatorServicesTests/
        ├── TempDirectory.swift
        ├── ConsoleDetectorTests.swift
        ├── TitleFormatterTests.swift
        ├── ROMImporterTests.swift
        ├── LibraryStoreTests.swift
        ├── SaveStateStoreTests.swift
        └── SettingsStoreTests.swift
```

## Implementation plan

The MVP was built bottom-up so every layer is testable before the one above it:

1. **Domain** — model the systems, library item, saves, input and errors; add
   pure filter/sort. *(Tested: `ConsoleTests`, `LibraryQueryTests`.)*
2. **Cores** — describe each emulator, resolve a console → core, and abstract
   launching behind a mockable protocol. *(Tested: `CoreRegistryTests`,
   `ExternalApplicationLauncherTests`.)*
3. **Services** — directory layout, atomic JSON persistence, console detection,
   checksums, title cleanup, ROM import, library/cover/save-state/settings
   stores, and the launch coordinator. *(Tested with temp directories.)*
4. **Composition** — `AppServices` wires everything from one `AppPaths`.
5. **UI** — `@MainActor` view models, then small SwiftUI views; drag-&-drop,
   search, sort, detail inspector, settings.
6. **App** — `@main`, async bootstrap with a recoverable error screen.

## Building & running

Requires **macOS 14+** and **Xcode 15+** (Swift 5.9).

```bash
# Run the test suites (logic layers)
swift test

# Build and launch the app
swift run EmulatorLauncher
# …or open Package.swift in Xcode and run the EmulatorLauncher scheme.
```

On first launch the app creates
`~/Library/Application Support/EmulatorLauncher/` for the library index, covers,
save states and settings. Install one or more of the supported emulators so the
launcher can hand games off to them.

> **Note:** This package targets macOS; `swift build`/`swift test` must be run on
> macOS (the UI layer uses AppKit/SwiftUI, and checksums use CryptoKit).

## Testing

Logic layers are covered by `XCTest`:

- Console metadata & persistence stability
- Library filtering, searching and sorting
- Core registry resolution (including invalid-preference fallback)
- External launcher (installed / not-installed / missing-ROM paths) via a mock
- Console detection, title formatting, ROM import (copy, dedupe, batch errors)
- Library, save-state and settings persistence round-trips

## Roadmap

- Embedded cores: implement `EmulatorLaunching` with in-process bridges to
  mGBA / SameBoy / melonDS / Lime3DS / Dolphin and a SwiftUI render surface.
- Per-game save-state thumbnails captured at save time.
- Online metadata/cover scraping (the model already carries a cover URL).
- In-app rebinding UI on top of the existing `ControllerProfile` model.
- iCloud / folder sync of battery saves.

## License

Provided as an MVP scaffold. The referenced emulator cores are independent
projects under their own licenses; install them separately.
