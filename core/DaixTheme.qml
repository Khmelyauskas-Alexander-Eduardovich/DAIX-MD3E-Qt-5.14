//Nucli de Daix | Core of Dash - Theme / Tema de disseny material expressiu
pragma Singleton
import QtQuick 2.12

QtObject {
    id: theme

    property bool darkMode: false
    property string contrastLevel: "standard"
    property var _customLight: ({})
    property var _customDark: ({})

    readonly property bool isMediumContrast: contrastLevel === "medium"
    readonly property bool isHighContrast: contrastLevel === "high"

    // Primary roles
    readonly property color primary: darkMode
        ? (_customDark.primary !== undefined ? _customDark.primary : (isHighContrast ? "#F6EDFF" : (isMediumContrast ? "#E2D2FF" : "#D0BCFF")))
        : (_customLight.primary !== undefined ? _customLight.primary : (isHighContrast ? "#2B1166" : (isMediumContrast ? "#4B3387" : "#6750A4")))
    readonly property color onPrimary: darkMode
        ? (_customDark.onPrimary !== undefined ? _customDark.onPrimary : (isHighContrast ? "#000000" : (isMediumContrast ? "#260B60" : "#381E72")))
        : (_customLight.onPrimary !== undefined ? _customLight.onPrimary : "#FFFFFF")
    readonly property color primaryContainer: darkMode
        ? (_customDark.primaryContainer !== undefined ? _customDark.primaryContainer : (isHighContrast ? "#CCB7FA" : (isMediumContrast ? "#634BA0" : "#4F378B")))
        : (_customLight.primaryContainer !== undefined ? _customLight.primaryContainer : (isHighContrast ? "#4B3387" : (isMediumContrast ? "#765FB6" : "#EADDFF")))
    readonly property color onPrimaryContainer: darkMode
        ? (_customDark.onPrimaryContainer !== undefined ? _customDark.onPrimaryContainer : (isHighContrast ? "#0F0033" : "#FFFFFF"))
        : (_customLight.onPrimaryContainer !== undefined ? _customLight.onPrimaryContainer : (isHighContrast ? "#FFFFFF" : (isMediumContrast ? "#FFFFFF" : "#21005D")))

    // Secondary roles
    readonly property color secondary: darkMode
        ? (_customDark.secondary !== undefined ? _customDark.secondary : (isHighContrast ? "#F5EDFF" : (isMediumContrast ? "#DFD5EF" : "#CCC2DC")))
        : (_customLight.secondary !== undefined ? _customLight.secondary : (isHighContrast ? "#272135" : (isMediumContrast ? "#464055" : "#625B71")))
    readonly property color onSecondary: darkMode
        ? (_customDark.onSecondary !== undefined ? _customDark.onSecondary : (isHighContrast ? "#000000" : "#332D41"))
        : (_customLight.onSecondary !== undefined ? _customLight.onSecondary : "#FFFFFF")
    readonly property color secondaryContainer: darkMode
        ? (_customDark.secondaryContainer !== undefined ? _customDark.secondaryContainer : (isHighContrast ? "#C8BED8" : (isMediumContrast ? "#5E576D" : "#4A4458")))
        : (_customLight.secondaryContainer !== undefined ? _customLight.secondaryContainer : (isHighContrast ? "#464055" : (isMediumContrast ? "#716A80" : "#E8DEF8")))
    readonly property color onSecondaryContainer: darkMode
        ? (_customDark.onSecondaryContainer !== undefined ? _customDark.onSecondaryContainer : (isHighContrast ? "#0D0919" : "#FFFFFF"))
        : (_customLight.onSecondaryContainer !== undefined ? _customLight.onSecondaryContainer : (isHighContrast ? "#FFFFFF" : (isMediumContrast ? "#FFFFFF" : "#1D192B")))

    // Tertiary roles
    readonly property color tertiary: darkMode
        ? (_customDark.tertiary !== undefined ? _customDark.tertiary : (isHighContrast ? "#FFECEF" : (isMediumContrast ? "#FFC9D8" : "#EFB8C8")))
        : (_customLight.tertiary !== undefined ? _customLight.tertiary : (isHighContrast ? "#3E1B27" : (isMediumContrast ? "#5F3744" : "#7D5260")))
    readonly property color onTertiary: darkMode
        ? (_customDark.onTertiary !== undefined ? _customDark.onTertiary : (isHighContrast ? "#000000" : "#492532"))
        : (_customLight.onTertiary !== undefined ? _customLight.onTertiary : "#FFFFFF")
    readonly property color tertiaryContainer: darkMode
        ? (_customDark.tertiaryContainer !== undefined ? _customDark.tertiaryContainer : (isHighContrast ? "#EBB4C4" : (isMediumContrast ? "#794E5C" : "#633B48")))
        : (_customLight.tertiaryContainer !== undefined ? _customLight.tertiaryContainer : (isHighContrast ? "#5F3744" : (isMediumContrast ? "#8D606F" : "#FFD8E4")))
    readonly property color onTertiaryContainer: darkMode
        ? (_customDark.onTertiaryContainer !== undefined ? _customDark.onTertiaryContainer : (isHighContrast ? "#1D030C" : "#FFFFFF"))
        : (_customLight.onTertiaryContainer !== undefined ? _customLight.onTertiaryContainer : (isHighContrast ? "#FFFFFF" : (isMediumContrast ? "#FFFFFF" : "#31111D")))

    // Error roles
    readonly property color error: darkMode
        ? (_customDark.error !== undefined ? _customDark.error : (isHighContrast ? "#FFECE9" : (isMediumContrast ? "#FFBAB5" : "#F2B8B5")))
        : (_customLight.error !== undefined ? _customLight.error : (isHighContrast ? "#600004" : (isMediumContrast ? "#8C0009" : "#B3261E")))
    readonly property color onError: darkMode
        ? (_customDark.onError !== undefined ? _customDark.onError : (isHighContrast ? "#000000" : "#601410"))
        : (_customLight.onError !== undefined ? _customLight.onError : "#FFFFFF")
    readonly property color errorContainer: darkMode
        ? (_customDark.errorContainer !== undefined ? _customDark.errorContainer : (isHighContrast ? "#FFAEA9" : "#8C1D18"))
        : (_customLight.errorContainer !== undefined ? _customLight.errorContainer : (isHighContrast ? "#8C0009" : "#F9DEDC"))
    readonly property color onErrorContainer: darkMode
        ? (_customDark.onErrorContainer !== undefined ? _customDark.onErrorContainer : (isHighContrast ? "#220001" : "#FFFFFF"))
        : (_customLight.onErrorContainer !== undefined ? _customLight.onErrorContainer : (isHighContrast ? "#FFFFFF" : "#410E0B"))

    // Surface & background roles
    readonly property color background: darkMode
        ? (_customDark.background !== undefined ? _customDark.background : "#141218")
        : (_customLight.background !== undefined ? _customLight.background : "#FEF7FF")
    readonly property color onBackground: darkMode
        ? (_customDark.onBackground !== undefined ? _customDark.onBackground : (isHighContrast ? "#FFFFFF" : "#E6E0E9"))
        : (_customLight.onBackground !== undefined ? _customLight.onBackground : (isHighContrast ? "#000000" : "#1D1B20"))
    readonly property color surface: darkMode
        ? (_customDark.surface !== undefined ? _customDark.surface : "#141218")
        : (_customLight.surface !== undefined ? _customLight.surface : "#FEF7FF")
    readonly property color onSurface: darkMode
        ? (_customDark.onSurface !== undefined ? _customDark.onSurface : (isHighContrast ? "#FFFFFF" : "#E6E0E9"))
        : (_customLight.onSurface !== undefined ? _customLight.onSurface : (isHighContrast ? "#000000" : "#1D1B20"))
    readonly property color surfaceVariant: darkMode
        ? (_customDark.surfaceVariant !== undefined ? _customDark.surfaceVariant : "#49454F")
        : (_customLight.surfaceVariant !== undefined ? _customLight.surfaceVariant : "#E7E0EC")
    readonly property color onSurfaceVariant: darkMode
        ? (_customDark.onSurfaceVariant !== undefined ? _customDark.onSurfaceVariant : (isHighContrast ? "#FFFFFF" : (isMediumContrast ? "#E0DAE6" : "#CAC4D0")))
        : (_customLight.onSurfaceVariant !== undefined ? _customLight.onSurfaceVariant : (isHighContrast ? "#000000" : (isMediumContrast ? "#38343E" : "#49454F")))

    // Surface container hierarchy
    readonly property color surfaceDim: darkMode
        ? (_customDark.surfaceDim !== undefined ? _customDark.surfaceDim : "#141218")
        : (_customLight.surfaceDim !== undefined ? _customLight.surfaceDim : "#DED8E1")
    readonly property color surfaceBright: darkMode
        ? (_customDark.surfaceBright !== undefined ? _customDark.surfaceBright : "#3B383E")
        : (_customLight.surfaceBright !== undefined ? _customLight.surfaceBright : "#FEF7FF")
    readonly property color surfaceContainerLowest: darkMode
        ? (_customDark.surfaceContainerLowest !== undefined ? _customDark.surfaceContainerLowest : "#0F0D13")
        : (_customLight.surfaceContainerLowest !== undefined ? _customLight.surfaceContainerLowest : "#FFFFFF")
    readonly property color surfaceContainerLow: darkMode
        ? (_customDark.surfaceContainerLow !== undefined ? _customDark.surfaceContainerLow : "#1D1B20")
        : (_customLight.surfaceContainerLow !== undefined ? _customLight.surfaceContainerLow : "#F7F2FA")
    readonly property color surfaceContainer: darkMode
        ? (_customDark.surfaceContainer !== undefined ? _customDark.surfaceContainer : "#211F26")
        : (_customLight.surfaceContainer !== undefined ? _customLight.surfaceContainer : "#F3EDF7")
    readonly property color surfaceContainerHigh: darkMode
        ? (_customDark.surfaceContainerHigh !== undefined ? _customDark.surfaceContainerHigh : "#2B2930")
        : (_customLight.surfaceContainerHigh !== undefined ? _customLight.surfaceContainerHigh : "#ECE6F0")
    readonly property color surfaceContainerHighest: darkMode
        ? (_customDark.surfaceContainerHighest !== undefined ? _customDark.surfaceContainerHighest : "#36343B")
        : (_customLight.surfaceContainerHighest !== undefined ? _customLight.surfaceContainerHighest : "#E6E0E9")

    // Outlines, scrim, shadow, inverse
    readonly property color outline: darkMode
        ? (_customDark.outline !== undefined ? _customDark.outline : (isHighContrast ? "#F2ECF8" : (isMediumContrast ? "#ABA6B1" : "#938F99")))
        : (_customLight.outline !== undefined ? _customLight.outline : (isHighContrast ? "#1D1B20" : (isMediumContrast ? "#57535D" : "#79747E")))
    readonly property color outlineVariant: darkMode
        ? (_customDark.outlineVariant !== undefined ? _customDark.outlineVariant : (isHighContrast ? "#CCC4D0" : (isMediumContrast ? "#6D6873" : "#49454F")))
        : (_customLight.outlineVariant !== undefined ? _customLight.outlineVariant : (isHighContrast ? "#49454F" : (isMediumContrast ? "#89848F" : "#CAC4D0")))
        readonly property color scrim: "#000000"
        readonly property color shadow: "#000000"
        readonly property color inverseSurface: darkMode
        ? (_customDark.inverseSurface !== undefined ? _customDark.inverseSurface : "#E6E0E9")
        : (_customLight.inverseSurface !== undefined ? _customLight.inverseSurface : "#322F35")
        readonly property color inverseOnSurface: darkMode
        ? (_customDark.inverseOnSurface !== undefined ? _customDark.inverseOnSurface : "#322F35")
        : (_customLight.inverseOnSurface !== undefined ? _customLight.inverseOnSurface : "#F5EFF7")
        readonly property color inversePrimary: darkMode
        ? (_customDark.inversePrimary !== undefined ? _customDark.inversePrimary : "#6750A4")
        : (_customLight.inversePrimary !== undefined ? _customLight.inversePrimary : "#D0BCFF")
        function relativeLuminance(c) {
        var r = c.r <= 0.03928 ? (c.r / 12.92) : Math.pow((c.r + 0.055) / 1.055, 2.4)
        var g = c.g <= 0.03928 ? (c.g / 12.92) : Math.pow((c.g + 0.055) / 1.055, 2.4)
        var b = c.b <= 0.03928 ? (c.b / 12.92) : Math.pow((c.b + 0.055) / 1.055, 2.4)
        return 0.2126 * r + 0.7152 * g + 0.0722 * b
        }
        function contrastRatio(colorA, colorB) {
        var l1 = relativeLuminance(Qt.darker(colorA, 1.0))
        var l2 = relativeLuminance(Qt.darker(colorB, 1.0))
        var bright = Math.max(l1, l2)
        var dark = Math.min(l1, l2)
        return (bright + 0.05) / (dark + 0.05)
        }
        function bestOnColor(bgColor) {
        var cWhite = Qt.rgba(1, 1, 1, 1)
        var cDark = Qt.rgba(0.114, 0.106, 0.125, 1)
        return contrastRatio(bgColor, cWhite) >= contrastRatio(bgColor, cDark) ? "#FFFFFF" : "#1D1B20"
        }
        function normalizeMap(obj) {
        var out = {}
        if (!obj) return out
        for (var rawKey in obj) {
        if (!obj.hasOwnProperty(rawKey)) continue
        var val = obj[rawKey]
        if (typeof val !== "string") continue
        var parts = String(rawKey).split(/[-_]/)
        var camel = parts.length > 0 ? parts.shift() : ""
        for (var i = 0; i < parts.length; i++) {
        if (parts[i].length > 0) {
        camel += parts[i].charAt(0).toUpperCase() + parts[i].slice(1)
        }
        }
        out[camel] = val
        }
        return out
        }
        function applyPaletteObject(obj, targetDark) {
        if (!obj) return
        var norm = normalizeMap(obj)
        var isDarkTarget = (targetDark !== undefined) ? Boolean(targetDark) : theme.darkMode
        if (isDarkTarget) {
        _customDark = norm
        } else {
        _customLight = norm
        }
        }
        function resetToBaseline() {
        _customLight = ({})
        _customDark = ({})
        }
        function loadFromJsonString(jsonText) {
        try {
        var parsed = JSON.parse(jsonText)
        if (parsed.darkMode !== undefined) {
        darkMode = Boolean(parsed.darkMode)
        }
        if (parsed.contrastLevel !== undefined) {
        contrastLevel = String(parsed.contrastLevel)
        }
        var rootObj = parsed.schemes ? parsed.schemes : parsed
        if (rootObj.light || rootObj.dark) {
        if (rootObj.light) _customLight = normalizeMap(rootObj.light)
        if (rootObj.dark) _customDark = normalizeMap(rootObj.dark)
        } else {
        applyPaletteObject(rootObj, darkMode)
        }
        return true
        } catch (e) {
        return false
        }
        }
        }
