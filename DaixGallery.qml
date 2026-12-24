import QtQuick 2.12
import QtQuick.Window 2.12
import "core"
import "controls"
import "." as RootDaix

Window {
    id: galleryWindow
    visible: true
    width: 640
    height: 920
    minimumWidth: 360
    minimumHeight: 480
    title: qsTr("Daix MD3E • Component Showcase")
    color: DaixTheme.background

    property int currentSection: 0
    property int selectedFilter: 0

    property int paletteIndex: 0
    readonly property var paletteNames: ["M3 Violet", "Lime Stealth", "Just Synthwave", "Pyrenees Crimson"]

    readonly property var sections: [
        "Backdrops",
        "Media",
        "Controls",
        "Navigation",
        "Dialogs"
    ]

    readonly property var sectionSubtitles: [
        "Cards, segmented lists & carousels",
        "Indicators, sliders & floating toolbars",
        "Buttons, groups, chips & selection",
        "Rails, tabs, sheets & menus",
        "Pickers, inputs, tooltips & dialogs"
    ]

    function cycleThemePalette() {
        paletteIndex = (paletteIndex + 1) % 4
        if (paletteIndex === 0) {
            DaixTheme.resetToBaseline()
        } else if (paletteIndex === 1) {
            DaixTheme.applyPaletteObject({
                primary: "#8CE000",
                onPrimary: "#182900",
                primaryContainer: "#294200",
                onPrimaryContainer: "#B8F556",
                secondary: "#B8CC99",
                secondaryContainer: "#394B22",
                onSecondaryContainer: "#D4E8B4"
            }, true)
            DaixTheme.applyPaletteObject({
                primary: "#4B7A00",
                onPrimary: "#FFFFFF",
                primaryContainer: "#C8F77E",
                onPrimaryContainer: "#142400",
                secondary: "#54633D",
                secondaryContainer: "#D7E8B9",
                onSecondaryContainer: "#131F02"
            }, false)
        } else if (paletteIndex === 2 ) {
            DaixTheme.applyPaletteObject({
                                             primary: "#7B16D6",
                                             surfaceTint: "#8E24F2",
                                             onPrimary: "#FFFFFF",
                                             primaryContainer: "#EBD4FF",
                                             onPrimaryContainer: "#290057",
                                             secondary: "#007B91",
                                             onSecondary: "#FFFFFF",
                                             secondaryContainer: "#B8F6FF",
                                             onSecondaryContainer: "#002A33",
                                             tertiary: "#A86800",
                                             onTertiary: "#FFFFFF",
                                             tertiaryContainer: "#FFE49E",
                                             onTertiaryContainer: "#361E00",
                                             error: "#D90429",
                                             onError: "#FFFFFF",
                                             errorContainer: "#FFD6DE",
                                             onErrorContainer: "#59000E",
                                             background: "#F6EEFF",
                                             onBackground: "#140929",
                                             surface: "#F6EEFF",
                                             onSurface: "#140929",
                                             surfaceVariant: "#E3D1FA",
                                             onSurfaceVariant: "#3B2266",
                                             outline: "#7042C2",
                                             outlineVariant: "#C4A3F5",
                                             shadow: "#08060F",
                                             scrim: "#08060F",
                                             inverseSurface: "#1D0E3D",
                                             inverseOnSurface: "#F3E8FF",
                                             inversePrimary: "#DE6BFF",
                                             surfaceDim: "#DAC2F7",
                                             surfaceBright: "#FAF5FF",
                                             surfaceContainerLowest: "#FFFFFF",
                                             surfaceContainerLow: "#EFE0FF",
                                             surfaceContainer: "#E6D0FF",
                                             surfaceContainerHigh: "#DCBEFF",
                                             surfaceContainerHighest: "#D1ABFF"
                                         }, false)
            DaixTheme.applyPaletteObject({
                                             primary: "#E066FF",
                                             surfaceTint: "#E066FF",
                                             onPrimary: "#28004D",
                                             primaryContainer: "#6D12C7",
                                             onPrimaryContainer: "#F4D9FF",
                                             secondary: "#26E6FF",
                                             onSecondary: "#00353D",
                                             secondaryContainer: "#004F5C",
                                             onSecondaryContainer: "#B8F6FF",
                                             tertiary: "#FFE135",
                                             onTertiary: "#362B00",
                                             tertiaryContainer: "#664800",
                                             onTertiaryContainer: "#FFF0A6",
                                             error: "#FF5C77",
                                             onError: "#4D0011",
                                             errorContainer: "#990024",
                                             onErrorContainer: "#FFD9E0",
                                             background: "#0B0717",
                                             onBackground: "#F2E8FF",
                                             surface: "#0B0717",
                                             onSurface: "#F2E8FF",
                                             surfaceVariant: "#26154D",
                                             onSurfaceVariant: "#C8B8F0",
                                             outline: "#9A38F5",
                                             outlineVariant: "#3D227A",
                                             shadow: "#000000",
                                             scrim: "#000000",
                                             inverseSurface: "#F2E8FF",
                                             inverseOnSurface: "#170C30",
                                             inversePrimary: "#7B16D6",
                                             surfaceDim: "#080512",
                                             surfaceBright: "#2B1859",
                                             surfaceContainerLowest: "#06040D",
                                             surfaceContainerLow: "#120B26",
                                             surfaceContainer: "#1A1038",
                                             surfaceContainerHigh: "#23164D",
                                             surfaceContainerHighest: "#2D1C63"
                                         }, true)

        } else {
            DaixTheme.applyPaletteObject({
                primary: "#FFB4AB",
                onPrimary: "#690005",
                primaryContainer: "#93000A",
                onPrimaryContainer: "#FFDAD6",
                secondary: "#F5BD48",
                secondaryContainer: "#5B4300",
                onSecondaryContainer: "#FFDF9E"
            }, true)
            DaixTheme.applyPaletteObject({
                primary: "#BA1A1A",
                onPrimary: "#FFFFFF",
                primaryContainer: "#FFDAD6",
                onPrimaryContainer: "#410002",
                secondary: "#785900",
                secondaryContainer: "#FFDF9E",
                onSecondaryContainer: "#251A00"
            }, false)
        }
    }

    // 1. Верхний TopAppBar
    DaixTopAppBar {
        id: topBar
        z: 10
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        title: sections[currentSection]
        subtitle: sectionSubtitles[currentSection] + " • " + paletteNames[paletteIndex]
        navigationIcon: "☰"
        variant: "large"
        actions: [
            { icon: DaixTheme.darkMode ? "☀" : "☾", label: "Dark Mode" },
            { icon: "◈", label: "Palette" }
        ]
        onNavigationClicked: navDrawer.openDrawer()
        onActionClicked: function(idx) {
            if (idx === 0) DaixTheme.darkMode = !DaixTheme.darkMode
            else if (idx === 1) galleryWindow.cycleThemePalette()
        }
    }

    // 2. Боковое навигационное меню
    DaixNavigationDrawer {
        id: navDrawer
        z: 40
        anchors.fill: parent
        drawerWidth: Math.min(320, galleryWindow.width - 48)
        height: galleryWindow.height
        variant: "modal"
        items: sections
        selectedIndex: galleryWindow.currentSection
        onItemSelected: function(idx) {
            galleryWindow.currentSection = idx
        }
    }

    // 3. Основной скролл-контейнер
    Flickable {
        id: mainScroll
        z: 1
        anchors.top: topBar.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: bottomNav.top
        anchors.margins: 16
        contentWidth: width
        contentHeight: contentCol.implicitHeight + 24
        clip: true

        Column {
            id: contentCol
            width: parent.width
            spacing: 16

            // =========================================================================
            // ВКЛАДКА 0: Backdrops (Cards, SegmentedButton, List, SplitButton, Carousel)
            // =========================================================================
            Loader {
                width: parent.width
                active: galleryWindow.currentSection === 0
                visible: active
                sourceComponent: Component {
                    Column {
                        width: parent.width
                        spacing: 16

                        DaixCard {
                            width: parent.width
                            interactive: false
                            variant: "elevated"

                            Column {
                                width: parent.width
                                spacing: 10

                                Text {
                                    text: qsTr("Featured Collection")
                                    font.family: DaixType.bodyFamily
                                    font.pixelSize: DaixType.titleMedium.pixelSize
                                    font.weight: DaixType.titleMedium.emphasizedWeight
                                    color: DaixTheme.onSurface
                                }

                                Text {
                                    text: qsTr("Curated M3 Expressive surfaces & segmented filters")
                                    font.family: DaixType.bodyFamily
                                    font.pixelSize: DaixType.bodyMedium.pixelSize
                                    color: DaixTheme.onSurfaceVariant
                                }

                                DaixSegmentedButton {
                                    width: parent.width
                                    model: ["All", "Favorites", "Local", "Online"]
                                    currentIndex: galleryWindow.selectedFilter
                                    onCurrentIndexChanged: galleryWindow.selectedFilter = currentIndex
                                }
                            }
                        }

                        DaixCard {
                            width: parent.width
                            interactive: false
                            variant: "filled"

                            Column {
                                width: parent.width
                                spacing: 12

                                Text {
                                    text: qsTr("Wallpapers & Segmented Shapes")
                                    font.family: DaixType.bodyFamily
                                    font.pixelSize: DaixType.titleMedium.pixelSize
                                    font.weight: DaixType.titleMedium.emphasizedWeight
                                    color: DaixTheme.onSurface
                                }

                                DaixList {
                                    width: parent.width
                                    segmented: true
                                    model: [
                                        "Nocturnal Pine Forest",
                                        "Monochrome Stealth",
                                        "Catalan Synthwave",
                                        "Nordic Folk Epics",
                                        "Daix Expressive Core"
                                    ]
                                }

                                DaixSplitButton {
                                    width: DaixToken.dp(200)
                                    text: qsTr("Apply Backdrop")
                                    onClicked: demoSnackbar.open = true
                                    onMenuToggled: sheet.openSheet()
                                }
                            }
                        }

                        DaixCard {
                            width: parent.width
                            interactive: false
                            variant: "outlined"

                            Column {
                                width: parent.width
                                spacing: 10

                                Text {
                                    text: qsTr("Multi-Browse Carousel (M3 Keylines)")
                                    font.family: DaixType.bodyFamily
                                    font.pixelSize: DaixType.titleMedium.pixelSize
                                    font.weight: DaixType.titleMedium.emphasizedWeight
                                    color: DaixTheme.onSurface
                                }

                                DaixCarousel {
                                    width: parent.width
                                    variant: "multiBrowse"
                                    model: [
                                        { title: "Alpine Mist", subtitle: "4K AMOLED" },
                                        { title: "Cyber Grid", subtitle: "Vector" },
                                        { title: "Solar Flare", subtitle: "Dynamic" },
                                        { title: "Deep Forest", subtitle: "Nature" },
                                        { title: "Obsidian", subtitle: "Minimal" }
                                    ]
                                }
                                }
                                }
                                }
                                }
                                }
                                // =========================================================================
                                // ВКЛАДКА 1: Media (ProgressIndicator, LoadingIndicator, Slider, Toolbar)
                                // =========================================================================
                                Loader {
                                width: parent.width
                                active: galleryWindow.currentSection === 1
                                visible: active
                                sourceComponent: Component {
                                Column {
                                width: parent.width
                                spacing: 16
                                DaixCard {
                                width: parent.width
                                interactive: false
                                variant: "elevated"
                                Column {
                                width: parent.width
                                spacing: 14
                                Text {
                                text: qsTr("Now Playing • Synth & Folk")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                color: DaixTheme.onSurface
                                }
                                Text {
                                text: qsTr("A dins d'un cub • 04:33 • 60 FPS GPU")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.bodyMedium.pixelSize
                                color: DaixTheme.onSurfaceVariant
                                }
                                DaixProgressIndicator {
                                width: parent.width
                                value: 0.68
                                wavy: true
                                variant: "linear"
                                }
                                DaixSlider {
                                width: parent.width
                                value: 68
                                showValueLabel: true
                                }
                                Row {
                                spacing: 16
                                DaixProgressIndicator {
                                indeterminate: true
                                wavy: true
                                variant: "circular"
                                }
                                DaixLoadingIndicator {
                                contained: true
                                }
                                }
                                DaixDivider {
                                width: parent.width
                                }
                                Text {
                                text: qsTr("Floating Expressive Toolbar")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.labelLarge.pixelSize
                                color: DaixTheme.onSurfaceVariant
                                }
                                DaixToolbar {
                                    variant: "floating"
                                    showLabels: true
                                    model: [
                                        { icon: "⏮", label: "Prev" },
                                        { icon: "▶", label: "Play", checked: true, checkable: true },
                                        { icon: "⏭", label: "Next" },
                                        { icon: "🔀", label: "Shuffle", checkable: true }
                                    ]
                                }



                                }
                                }
                                }
                                }
                                }
                                // =========================================================================
                                // ВКЛАДКА 2: Controls (Buttons, ButtonGroup, FAB, IconButton, Switch, Checkbox, Radio, Chip, Badge)
                                // =========================================================================
                                Loader {
                                width: parent.width
                                active: galleryWindow.currentSection === 2
                                visible: active
                                sourceComponent: Component {
                                DaixCard {
                                width: parent.width
                                interactive: false
                                variant: "elevated"
                                Column {
                                width: parent.width
                                spacing: 14
                                Text {
                                text: qsTr("M3 Expressive Buttons & Groups")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                color: DaixTheme.onSurface
                                }
                                Flow {
                                width: parent.width
                                spacing: 10
                                DaixButton { variant: "filled"; text: qsTr("Filled") }
                                DaixButton { variant: "filledTonal"; text: qsTr("Tonal") }
                                DaixButton { variant: "elevated"; text: qsTr("Elevated") }
                                DaixButton { variant: "outlined"; text: qsTr("Outlined") }
                                DaixButton { variant: "text"; text: qsTr("Text Action") }
                                }
                                DaixButtonGroup {
                                width: parent.width
                                connected: true
                                selectionMode: "single"
                                model: [
                                { label: "Day", icon: "☀" },
                                { label: "Week", icon: "📅" },
                                { label: "Month", icon: "★" }
                                ]
                                }
                                DaixDivider { width: parent.width }
                                Text {
                                text: qsTr("FAB, IconButton & Badges")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                color: DaixTheme.onSurface
                                }
                                Row {
                                spacing: 14
                                DaixFloatingActionButton {
                                glyph: "+"
                                variant: "primaryContainer"
                                sizeVariant: "standard"
                                expanded: true
                                text: qsTr("New Action")
                                onClicked: demoSnackbar.open = true
                                }
                                Item {
                                width: DaixToken.dp(56)
                                height: DaixToken.dp(56)
                                DaixIconButton {
                                anchors.centerIn: parent
                                variant: "filled"
                                size: "medium"
                                glyph: "🔔"
                                onClicked: demoSnackbar.open = true
                                }
                                DaixBadge {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                count: 12
                                }
                                }
                                }
                                DaixDivider { width: parent.width }
                                Text {
                                text: qsTr("Selection & Chips")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                color: DaixTheme.onSurface
                                }
                                Flow {
                                width: parent.width
                                spacing: 10
                                DaixChip { variant: "filter"; selected: true; label: "M3 Expressive" }
                                DaixChip { variant: "assist"; leadingIcon: "⚡"; label: "60 FPS GPU"; pill: true }
                                DaixChip { variant: "input"; closable: true; label: "Pure QML" }
                                }
                                DaixSwitch {
                                width: parent.width
                                label: qsTr("Hardware DaixRectangle Acceleration")
                                checked: true
                                }
                                DaixCheckbox {
                                width: parent.width
                                label: qsTr("Enable Spring Overshoot Physics")
                                checked: true
                                }
                                DaixRadioButton {
                                width: parent.width
                                label: qsTr("Standard Contrast (WCAG AA)")
                                checked: true
                                }
                                }
                                }
                                }
                                }
                                // =========================================================================
                                // ВКЛАДКА 3: Navigation (Tabs, NavigationRail, BottomSheet, SideSheet, Menu)
                                // =========================================================================
                                Loader {
                                width: parent.width
                                active: galleryWindow.currentSection === 3
                                visible: active
                                sourceComponent: Component {
                                Column {
                                width: parent.width
                                spacing: 16
                                DaixCard {
                                width: parent.width
                                interactive: false
                                variant: "elevated"
                                Column {
                                width: parent.width
                                spacing: 12
                                Text {
                                text: qsTr("Primary & Secondary Tabs")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                color: DaixTheme.onSurface
                                }
                                DaixTabs {
                                width: parent.width
                                primary: true
                                model: [
                                { label: "Tracks", icon: "🎵" },
                                { label: "Albums", icon: "💿" },
                                { label: "Artists", icon: "🎤" }
                                ]
                                }
                                DaixTabs {
                                width: parent.width
                                model: ["Overview", "Specs", "Motion"]
                                }
                                }
                                }
                                DaixCard {
                                width: parent.width
                                interactive: false
                                variant: "filled"
                                Column {
                                width: parent.width
                                spacing: 12
                                Text {
                                text: qsTr("Sheets, Rail & Expressive Menu")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                color: DaixTheme.onSurface
                                }
                                Row {
                                spacing: 12
                                DaixNavigationRail {
                                model: [
                                { label: "Home", icon: "🏠" },
                                { label: "Search", icon: "🔍" },
                                { label: "Library", icon: "📚" }
                                ]
                                }
                                Column {
                                width: Math.max(DaixToken.dp(180), parent.width - DaixToken.dp(100))
                                spacing: 10
                                DaixButton {
                                width: parent.width
                                variant: "filled"
                                text: qsTr("Open Bottom Sheet")
                                onClicked: sheet.openSheet()
                                }
                                DaixButton {
                                width: parent.width
                                variant: "filledTonal"
                                text: qsTr("Open Side Sheet")
                                onClicked: sideSheet.openSheet()
                                }
                                DaixButton {
                                width: parent.width
                                variant: "outlined"
                                text: qsTr("Toggle Menu")
                                onClicked: demoMenu.open = !demoMenu.open
                                }
                                DaixMenu {
                                id: demoMenu
                                width: parent.width
                                open: true
                                model: [
                                { label: "Share Link", icon: "🔗" },
                                { label: "Duplicate", icon: "📋" },
                                { label: "Delete", icon: "🗑", destructive: true }
                                ]
                                }
                                }
                                }
                                }
                                }
                                }
                                }
                                }
                                // =========================================================================
                                // ВКЛАДКА 4: Dialogs, Pickers, SearchBar, TextField, ScrollField, Tooltip
                                // =========================================================================
                                Loader {
                                width: parent.width
                                active: galleryWindow.currentSection === 4
                                visible: active
                                sourceComponent: Component {
                                Column {
                                width: parent.width
                                spacing: 16
                                DaixSearchBar {
                                width: parent.width
                                placeholder: qsTr("Search Daix MD3E components...")
                                expandOnFocus: true
                                suggestions: [
                                { label: "DaixFloatingActionButton", subtitle: "M3E 56/80/96dp morphing" },
                                { label: "DaixCarousel", subtitle: "Multi-browse keylines" },
                                { label: "DaixButtonGroup", subtitle: "Connected & standard" }
                                ]
                                }
                                DaixCard {
                                width: parent.width
                                interactive: false
                                variant: "elevated"
                                Column {
                                width: parent.width
                                spacing: 12
                                Text {
                                text: qsTr("Text Fields & Scroll Wheel")
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                color: DaixTheme.onSurface
                                }
                                DaixTextField {
                                width: parent.width
                                variant: "filled"
                                label: qsTr("Filled Text Field")
                                placeholderText: qsTr("Type here...")
                                leadingIcon: "✎"
                                }
                                DaixTextField {
                                width: parent.width
                                variant: "outlined"
                                label: qsTr("Outlined Text Field")
                                supportingText: qsTr("Supports counter, error state & RTL")
                                maxLength: 32
                                showCounter: true
                                }
                                Row {
                                spacing: 16
                                DaixScrollField {
                                fromValue: 0
                                toValue: 23
                                selectedIndex: 9
                                }
                                DaixScrollField {
                                values: ["00", "15", "30", "45"]
                                selectedIndex: 2
                                }
                                Column {
                                spacing: 8
                                DaixButton {
                                variant: "filled"
                                text: qsTr("Open Dialog")
                                onClicked: demoDialog.open = true
                                }
                                DaixButton {
                                variant: "filledTonal"
                                text: qsTr("Toggle Tooltip")
                                onClicked: demoTooltip.open = !demoTooltip.open
                                }
                                }
                                }
                                DaixTooltip {
                                id: demoTooltip
                                width: parent.width
                                variant: "rich"
                                open: false
                                title: qsTr("M3 Expressive Rich Tooltip")
                                text: qsTr("Pure QtQuick 2.12 without C++ or git-lfs.")
                                confirmText: qsTr("Got it")
                                }
                                }
                                }
                                DaixDatePicker {
                                width: parent.width
                                variant: "docked"
                                }
                                DaixTimePicker {
                                width: parent.width
                                is24Hour: true
                                }
                                }
                                }
                                }
                                }
                                }
                                // 4. Нижняя панель навигации
                                DaixNavigationBar {
                                id: bottomNav
                                z: 10
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                model: [
                                { label: "Backdrops", icon: "🖼" },
                                { label: "Media", icon: "🎵" },
                                { label: "Controls", icon: "🎛" },
                                { label: "Navigation", icon: "🧭" },
                                { label: "Dialogs", icon: "💬" }
                                ]
                                currentIndex: galleryWindow.currentSection
                                onCurrentIndexChangedByUser: function(idx) {
                                galleryWindow.currentSection = idx
                                }
                                }
                                // 5. Глобальный Snackbar над нижней панелью
                                DaixSnackbar {
                                id: demoSnackbar
                                z: 50
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: bottomNav.top
                                anchors.bottomMargin: 12
                                open: false
                                text: qsTr("Action applied with M3E spring physics")
                                actionText: qsTr("Undo")
                                showCloseIcon: true
                                durationMs: 4000
                                }
                                // 6. Модальный BottomSheet
                                DaixBottomSheet {
                                id: sheet
                                anchors.fill: parent
                                preferredHeight: 300
                                title: qsTr("Quick Actions")
                                subtitle: qsTr("M3 Expressive • Hardware DaixRectangle")
                                showCloseButton: true
                                z: 100
                                Column {
                                width: parent.width
                                spacing: 12
                                DaixButton {
                                width: parent.width
                                variant: "filled"
                                text: qsTr("Set Home & Lock Wallpaper")
                                onClicked: sheet.closeSheet()
                                }
                                DaixButton {
                                width: parent.width
                                variant: "filledTonal"
                                text: qsTr("Generate Dynamic M3 Palette")
                                onClicked: sheet.closeSheet()
                                }
                                DaixButton {
                                width: parent.width
                                variant: "outlined"
                                text: qsTr("Cancel")
                                onClicked: sheet.closeSheet()
                                }
                                }
                                }
                                // 7. Модальный SideSheet
                                DaixSideSheet {
                                id: sideSheet
                                anchors.fill: parent
                                title: qsTr("Filters & Settings")
                                z: 100
                                Column {
                                width: parent.width
                                spacing: 12
                                DaixCheckbox {
                                width: parent.width
                                label: qsTr("High Contrast Mode")
                                checked: DaixTheme.contrastLevel === "high"
                                onToggled: function(c) {
                                DaixTheme.contrastLevel = c ? "high" : "standard"
                                }
                                }
                                DaixSwitch {
                                width: parent.width
                                label: qsTr("Reduce Motion")
                                checked: DaixMotion.reduceMotion
                                onToggled: function(c) {
                                DaixMotion.reduceMotion = c
                                }
                                }
                                }
                                }
                                // 8. Модальный Dialog
                                DaixDialog {
                                id: demoDialog
                                anchors.fill: parent
                                z: 110
                                open: false
                                icon: "✨"
                                title: qsTr("Daix MD3E v0.1.0")
                                text: qsTr("All 30 Material 3 Expressive components are running in pure QtQuick 2.12!")
                                confirmText: qsTr("Awesome")
                                dismissText: qsTr("Close")
                                }
                                }
