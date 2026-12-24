pragma Singleton
import QtQuick 2.12
import QtQuick.Window 2.12

QtObject {
    id: token

    property real scaleFactor: 1.0
    property real fontScale: 1.0
    property real baseDensity: Screen.pixelDensity ? (Screen.pixelDensity * 25.4 / 160.0) : 1.0

    readonly property real effectiveScale: Math.max(0.5, baseDensity * scaleFactor)
    readonly property real effectiveFontScale: Math.max(0.75, effectiveScale * fontScale)

    function dp(value) {
        return Math.round(value * effectiveScale)
    }

    function sp(value) {
        return Math.round(value * effectiveFontScale)
    }

    function nestedRadius(outerRadius, gapPx) {
        return Math.max(0, outerRadius - gapPx)
    }

    // Standard spacing tokens
    readonly property int spacingXs: dp(4)
    readonly property int spacingSm: dp(8)
    readonly property int spacingMd: dp(12)
    readonly property int spacingLg: dp(16)
    readonly property int spacingXl: dp(24)
    readonly property int spacing2Xl: dp(32)

    // Standard corner radius tokens
    readonly property int radiusNone: 0
    readonly property int radiusXs: dp(4)
    readonly property int radiusSm: dp(8)
    readonly property int radiusMd: dp(12)
    readonly property int radiusLg: dp(16)
    readonly property int radiusXl: dp(28)
    readonly property int radiusFull: dp(9999)

    // State & surface opacities
    readonly property real hoverOpacity: 0.08
    readonly property real focusOpacity: 0.10
    readonly property real pressedOpacity: 0.12
    readonly property real draggedOpacity: 0.16
    readonly property real disabledContentOpacity: 0.38
    readonly property real disabledContainerOpacity: 0.12
    readonly property real scrimOpacity: 0.32

    // Touch targets & common component dimensions
    readonly property int minTouchTarget: dp(48)
    readonly property int iconSizeSm: dp(18)
    readonly property int iconSizeMd: dp(24)
    readonly property int iconSizeLg: dp(32)
    readonly property int iconSizeXl: dp(48)

    // Elevation levels (dp offsets)
    readonly property int elevationLevel0: 0
    readonly property int elevationLevel1: dp(1)
    readonly property int elevationLevel2: dp(3)
    readonly property int elevationLevel3: dp(6)
    readonly property int elevationLevel4: dp(8)
    readonly property int elevationLevel5: dp(12)
}