_An ironical answer to `hypengw/QmlMaterial` (no offense)_

# Daix MD3E

Pure QML (`QtQuick 2.12+`) UI toolkit targeting Material 3 Expressive patterns for Qt 5.12+ and Qt 6 without C++ plugins, `git-lfs`, or extra build steps.

## Scope & Status

- **Status:** Active development (`dev`). Some M3E shapes, transitions, and contrast tokens are still being refined.
- **Core primitives:** `DaixTheme`, `DaixToken`, `DaixType`, `DaixMotion`, `DaixMaterialShapes.js`, `DaixRectangle`, `DaixShape`, `DaixTransition`.
- **Controls:** 30 components across buttons, navigation, containers, inputs, and feedback (`DaixButton`, `DaixNavigationRail`, `DaixCarousel`, `DaixDialog`, etc.).

## Repository Structure

```text
DaixMD3E/
├── Daix/
│   ├── qmldir
│   ├── core/
│   ├── necc/
│   ├── controls/
│   └── misc/          # Move DaixStepper here or update the table below
├── DaixGallery.qml
├── README.md
└── LICENSE            # GPL-3.0
```

## Quick Start

1. Add the parent directory of `Daix/` to `QML_IMPORT_PATH` (or `engine.addImportPath(...)`).
2. Add `QT += svg` in `.pro` if you load `.svg` assets via `DaixIcon`.
3. Import `Daix 1.0` consistently across the app and controls (avoid mixing relative `../core` imports with module imports in Qt 5.12 to prevent duplicate singleton instances).

```qml
import QtQuick 2.12
import QtQuick.Window 2.12
import Daix 1.0

Window {
    width: 412
    height: 820
    visible: true
    color: DaixTheme.background

    DaixButton {
        anchors.centerIn: parent
        variant: "filled"
        toggleable: true
        text: "Toggle Dark Mode"
        onClicked: DaixTheme.darkMode = !DaixTheme.darkMode
    }
}
```

## Known Issues

- **Singleton duplication in Qt 5.12:** Mixing relative imports (`../core`) and module imports (`Daix 1.0`) can split `DaixTheme` instances.
- **Navigation gallery layout loop:** Check explicit width/anchor constraints around `DaixNavigationRail` inside `DaixGallery.qml`.
- **Split button anchor warning:** Review child anchors inside `DaixSplitButton.qml`.
- **Glyph fallbacks:** Desktop font stacks may render missing emoji glyphs as tofu; prefer monochrome symbols or SVG icons.

## License

GNU General Public License v3.0 (`LICENSE`).
