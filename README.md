# Daix MD3E

**Material 3 Expressive (Android 16) UI Toolkit for Pure `QtQuick 2.12+` (Qt 5 & Qt 6)**

A complete, zero-dependency, GPU-accelerated QML component library implementing Google's **Material 3** and **Material 3 Expressive** design systems — complete with spring overshoot physics, asymmetric corner morphing (`Pill ↔ Square`), 35 expressive M3 shapes, official M3 motion transitions, RTL support, and WCAG contrast tiers.

---

### 🎯 An Ironical Answer to `hypengw/QmlMaterial`

*No offense to `hypengw/QmlMaterial` — it's a solid C++ engine **if** you enjoy compiling half of Skia, installing `git-lfs` just to clone an icon font, and locking your app to **Qt 6.8+**.*

**Daix MD3E** throws the gauntlet back with **100% Pure QML (`QtQuick 2.12+`)**:
* **Zero C++ boilerplate.** Zero CMake `FetchContent`. Zero `git-lfs`.
* **Runs anywhere** — from legacy **Qt 5.12** embedded Linux / mobile targets to modern **Qt 6**.
* **Full Material 3 Expressive (Android 16)** motion & shapes out of the box: spring overshoot (`spatialFast` / `spatialDefault`), 35 morphing M3E shapes (`DaixShape`), M3 screen transitions (`DaixTransition`), `DaixRectangle` per-corner GPU geometry, and dynamic palette switching.

*Just drop the `Daix/` module folder in, `import Daix 1.0`, and ship.* 🚀

---

## ✨ Key Features

* **100% Pure QML (`QtQuick 2.12` + `QtQuick.Shapes 1.12`)** — works without C++ plugins or custom builds.
* **Material 3 Expressive Physics (`DaixMotion` & `DaixTransition`)** — spring curves with natural overshoot, 4 official M3 transition patterns (`Shared Axis`, `Fade Through`, `Container Transform`, `Fade`), plus `reduceMotion` accessibility mode.
* **Expressive Geometry (`DaixRectangle` & `DaixShape`)** — independent 4-corner radius animation (`topLeftRadius`, `topRightRadius`, `bottomLeftRadius`, `bottomRightRadius`), built-in M3 state layers (`hover 0.08`, `focus 0.10`, `pressed 0.10`), and 35 official M3E shapes with smooth morphing.
* **Dynamic Theming & Contrast Levels (`DaixTheme`)** — Light/Dark mode, Google Material Theme Builder / `matugen` JSON import (`loadFromJsonString`), WCAG `contrastRatio()` helper, and 3 official M3 contrast levels (`standard`, `medium`, `high`).
* **Full RTL & Keyboard Accessibility** — automatic `Qt.RightToLeft` mirroring, `48×48 dp` minimum touch targets, `3 dp` keyboard focus rings, and full SVG/PNG icon support (`DaixIcon`).

---

## 📂 Repository Structure

```text
DaixMD3E/
├── Daix/                  # Ready-to-use QML module (import Daix 1.0)
│   ├── qmldir             # Module manifest (singletons + all components)
│   ├── core/              # DaixTheme, DaixToken, DaixType, DaixMotion, DaixMaterialShapes.js
│   ├── necc/              # DaixRectangle, DaixShape (35 M3E shapes), DaixTransition (M3 transitions) and DaixStepper
│   ├── controls/          # 30 official Material 3 / M3 Expressive components
├── DaixGallery.qml             # Interactive showcase (It have a bug - the hung of "Navigation" page, reason: Navigation rail)
├── README.md
└── LICENSE                # GNU General Public License v3.0
```

---

## 📦 Components (30 Controls + Core, Primitives & Misc)

| Module | Components |
| :--- | :--- |
| **`core/`** | `DaixTheme`, `DaixToken`, `DaixType`, `DaixMotion`, `DaixMaterialShapes.js` |
| **`necc/`** | `DaixRectangle`, `DaixShape` (35 M3E morphing shapes), `DaixTransition` (`sharedAxisX/Y/Z`, `fadeThrough`, `containerTransform`, `fade`) |
| **`controls/` (Buttons & Actions)** | `DaixButton`, `DaixIconButton`, `DaixFloatingActionButton` (Standard / Medium / Large / Extended / Menu), `DaixSplitButton`, `DaixSegmentedButton`, `DaixButtonGroup` (Connected & Standard) |
| **`controls/` (Navigation)** | `DaixTopAppBar`, `DaixNavigationBar` (Adaptive Vertical/Horizontal), `DaixNavigationRail` (Collapsed 96dp / Expanded / Modal), `DaixNavigationDrawer`, `DaixTabs` (Primary & Secondary), `DaixToolbar` (Standard / Floating / Vibrant) |
| **`controls/` (Containers & Lists)** | `DaixCard` (Elevated / Filled / Outlined), `DaixList` (Segmented M3E & Standard), `DaixCarousel` (Multi-browse / Hero / Center-aligned / Uncontained), `DaixBottomSheet`, `DaixSideSheet`, `DaixDivider` |
| **`controls/` (Selection & Inputs)** | `DaixTextField` (Filled & Outlined), `DaixSearchBar`, `DaixCheckbox` (Tristate), `DaixRadioButton`, `DaixSwitch`, `DaixSlider`, `DaixChip` (Assist / Filter / Input / Suggestion), `DaixScrollField` |
| **`controls/` (Feedback & Pickers)** | `DaixProgressIndicator` (Linear & Circular Wavy), `DaixLoadingIndicator` (M3E Shape Morphing), `DaixSnackbar`, `DaixDialog` (Basic & Fullscreen), `DaixTooltip` (Plain & Rich), `DaixMenu`, `DaixBadge`, `DaixDatePicker` (Single / Range / Input), `DaixTimePicker` (12h / 24h / Input) |
| **`misc/`** | `DaixStepper` (Horizontal & Vertical linear/non-linear stepper) |

---

## 🚀 Quick Start

1. Copy the `Daix/` folder into your project root and add its parent directory to your QML import path (in `.pro`: `QML_IMPORT_PATH += $$PWD`, or in C++: `engine.addImportPath("qrc:/")`).
2. *(Optional)* Add `QT += svg` in your `.pro` file if you plan to use `.svg` icons in `DaixIcon`.
3. Import and build:

```qml
import QtQuick 2.12
import QtQuick.Window 2.12
import Daix 1.0

Window {
    visible: true
    width: 412
    height: 820
    color: DaixTheme.background

    Column {
        anchors.centerIn: parent
        spacing: DaixToken.dp(16)

        DaixShape {
            anchors.horizontalCenter: parent.horizontalCenter
            shape: DaixTheme.darkMode ? "SoftBurst" : "Cookie7Sided"
            fillColor: DaixTheme.primaryContainer

            DaixIcon {
                anchors.centerIn: parent
                glyph: DaixTheme.darkMode ? "☀" : "☾"
                color: DaixTheme.onPrimaryContainer
            }
        }

        DaixButton {
            variant: "filled"
            toggleable: true
            text: "Toggle Dark Mode"
            onClicked: DaixTheme.darkMode = !DaixTheme.darkMode
        }
    }
}
```

### Loading Dynamic Palettes (Material Theme Builder / `matugen`)

```qml
Component.onCompleted: {
    DaixTheme.applyPaletteObject({
        primary: "#8CE000",
        onPrimary: "#182900",
        primaryContainer: "#294200",
        onPrimaryContainer: "#B8F556"
    }, true) // true = dark scheme, false = light scheme
}
```

---

## 🗺 Roadmap & Known Issues (TO-DO)

### Known Issues (Qt 5.12 / QML Engine Specifics)
* [ ] **Dual `DaixTheme` Singleton Instance on Relative Imports (`QtQuick 2.12`):** Importing `"core"` in the root app while controls use `import "../core"` causes Qt 5.12 to instantiate two separate `DaixTheme` singletons, preventing dynamic `darkMode` text recoloring inside controls. **Fix in progress:** unifying all internal imports to `import ".."` under the single `import Daix 1.0` module manifest (`qmldir`).
* [ ] **`DaixSplitButton` Anchor Warning:** Remove horizontal anchor overrides on child items inside internal `Row` (`DaixSplitButton.qml:212`).
* [ ] **Linux Desktop Font Fallback (`tofu` glyphs):** Default Ubuntu/Budgie system fonts lack color web-emojis (`🎵`, `🖼`, `🧭`); replace showcase glyphs with strict monochrome Unicode symbols or bundled `.svg` Material Symbols.

### Planned Improvements & Refactoring
* [ ] **Repository Structure Finalization:** Clean up root layout into `Daix/` (`core/`, `necc/`, `controls/`, `misc/`, `qmldir`) + `examples/DaixGallery.qml` + `.gitignore` + `GPL-3.0 LICENSE`.
* [ ] **Unified Module Imports (`import Daix 1.0`):** Migrate all controls from relative `import "../core"` to clean module-level imports so theme switching and custom `matugen` palettes propagate everywhere out of the box.
* [ ] **`DaixTopAppBar` & Dialogs Internal Composition:** Refactor internal action buttons in `DaixTopAppBar`, `DaixDialog`, `DaixDatePicker`, and `DaixTimePicker` to reuse native `DaixIconButton` and `DaixButton` primitives.
* [ ] **M3E Component Polish & Additions:**
  * [ ] Deep-polish `DaixCarousel` keyline masking, smooth click-to-scroll physics, and multi-browse layout transitions.
  * [ ] Add `DaixPullToRefresh` (with `DaixLoadingIndicator` shape morphing) and standalone `DaixSearchView` / `DaixBanner` into `controls/` or `misc/`.
  * [ ] Build out `DaixTransition` integration helpers for standard `QtQuick.Controls` `StackView`.

---

##NOTE: **IT MAY DON'T LOOK LIKE GOOGLE'S MATERIAL 3 EXPRESSIVE / DESIGN, IT'S DEVEL**

## 📄 License

**GNU General Public License v3.0 (GPL-3.0)** — free to use, study, modify, and distribute under the terms of the GNU GPLv3. Any derivative work or software distributing this library must also be licensed under **GPL-3.0**.
