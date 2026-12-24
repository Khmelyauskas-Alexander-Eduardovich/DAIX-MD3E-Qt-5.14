//DaixIconButton
import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    property bool enabled: true
    property bool checkable: false
    property bool checked: false
    property string variant: "standard" // "standard" | "filled" | "tonal" | "outlined"
    property string size: "sm"          // "xs" | "sm" | "medium" | "lg" | "xl"
    property string shape: "round"      // "round" | "square"
    property bool reduceMotion: DaixMotion.reduceMotion

    property url iconSource: ""
    property url checkedIconSource: ""
    property string glyph: ""
    property string checkedGlyph: ""

    signal clicked()
    signal toggled(bool checked)

    // Точные размеры контейнеров по спеке Material 3 Expressive IconButton
    readonly property int containerSize: {
        if (size === "xs") return DaixToken.dp(32)
        if (size === "medium") return DaixToken.dp(56)
        if (size === "lg") return DaixToken.dp(96)
        if (size === "xl") return DaixToken.dp(136)
        return DaixToken.dp(40) // "sm"
    }

    readonly property int iconDim: {
        if (size === "xs") return DaixToken.dp(20)
        if (size === "lg") return DaixToken.dp(32)
        if (size === "xl") return DaixToken.dp(40)
        return DaixToken.dp(24) // "sm" и "medium"
    }

    readonly property int touchDim: Math.max(DaixToken.dp(48), containerSize)

    readonly property int squareRadius: {
        if (size === "xs" || size === "sm") return DaixToken.dp(12)
        if (size === "medium") return DaixToken.dp(16)
        if (size === "lg" || size === "xl") return DaixToken.dp(28)
        return DaixToken.dp(12)
    }

    readonly property int pressedRadius: {
        if (size === "xs" || size === "sm") return DaixToken.dp(8)
        if (size === "medium") return DaixToken.dp(12)
        if (size === "lg" || size === "xl") return DaixToken.dp(16)
        return DaixToken.dp(10)
    }

    readonly property real targetRadius: {
        if (iconMouse.pressed) return pressedRadius
        if (root.shape === "square") {
            return (root.checkable && root.checked) ? (containerSize * 0.5) : squareRadius
        }
        return (root.checkable && root.checked) ? squareRadius : (containerSize * 0.5)
    }

    property real animRadius: targetRadius

    Behavior on animRadius {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 4.5
            damping: 0.36
            epsilon: 0.25
        }
    }

    readonly property color containerColor: {
        if (!root.enabled) {
            return (variant === "standard" || variant === "outlined")
                ? "transparent"
                : DaixTheme.surfaceContainerHighest
        }
        if (root.checkable) {
            if (variant === "filled") {
                return root.checked ? DaixTheme.primary : DaixTheme.surfaceContainerHighest
            }
            if (variant === "tonal") {
                return root.checked ? DaixTheme.secondaryContainer : DaixTheme.surfaceContainerHighest
            }
            if (variant === "outlined") {
                return root.checked ? DaixTheme.inverseSurface : "transparent"
            }
            return "transparent"
        }
        if (variant === "filled") return DaixTheme.primary
        if (variant === "tonal") return DaixTheme.secondaryContainer
        return "transparent"
    }

    readonly property color contentColor: {
        if (!root.enabled) return DaixTheme.onSurfaceVariant
        if (root.checkable) {
            if (variant === "filled") {
                return root.checked ? DaixTheme.onPrimary : DaixTheme.primary
            }
            if (variant === "tonal") {
                return root.checked ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
            }
            if (variant === "outlined") {
                return root.checked ? DaixTheme.inverseOnSurface : DaixTheme.onSurfaceVariant
            }
            return root.checked ? DaixTheme.primary : DaixTheme.onSurfaceVariant
        }
        if (variant === "filled") return DaixTheme.onPrimary
        if (variant === "tonal") return DaixTheme.onSecondaryContainer
        return DaixTheme.onSurfaceVariant
    }

    readonly property color borderColor: {
        if (variant !== "outlined") return "transparent"
        if (!root.enabled) return DaixTheme.outlineVariant
        if (root.checkable && root.checked) return "transparent"
        return DaixTheme.outline
    }

    readonly property url activeSource: (root.checkable && root.checked && root.checkedIconSource.toString() !== "")
        ? root.checkedIconSource
        : root.iconSource

    readonly property string activeGlyph: (root.checkable && root.checked && root.checkedGlyph !== "")
        ? root.checkedGlyph
        : root.glyph

    implicitWidth: touchDim
    implicitHeight: touchDim
    opacity: root.enabled ? 1.0 : DaixToken.disabledContentOpacity

    // Focus ring (только при клавиатурной навигации)
    Rectangle {
        visible: iconMouse.activeFocus && iconMouse.hasKeyboardFocus && !iconMouse.pressed && root.enabled
        anchors.centerIn: container
        width: container.width + DaixToken.dp(10)
        height: container.height + DaixToken.dp(10)
        radius: root.animRadius + DaixToken.dp(5)
        color: "transparent"
        border.width: DaixToken.dp(3)
        border.color: DaixTheme.secondary
    }

    // Единый аппаратный GPU-контейнер + State Layer на DaixRectangle (0 артефактов!)
    DaixRectangle {
        id: container
        anchors.centerIn: parent
        width: root.containerSize
        height: root.containerSize
        fillColor: root.containerColor
        borderColor: root.borderColor
        borderWidth: root.variant === "outlined" ? DaixToken.dp(1) : 0
        stateLayerColor: root.contentColor
        stateLayerOpacity: {
            if (!root.enabled) return 0.0
            if (iconMouse.pressed) return DaixToken.pressedOpacity
            if (iconMouse.isHovered) return DaixToken.hoverOpacity
            return 0.0
        }
        topLeftRadius: root.animRadius
        topRightRadius: root.animRadius
        bottomLeftRadius: root.animRadius
        bottomRightRadius: root.animRadius

        Behavior on fillColor {
            enabled: !root.reduceMotion
            ColorAnimation {
                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                easing.type: DaixMotion.active.effectsFast.easingType
            }
        }
    }

    DaixIcon {
        anchors.centerIn: container
        visible: root.activeSource.toString() !== "" || root.activeGlyph !== ""
        source: root.activeSource.toString() !== "" ? root.activeSource : ""
        glyph: root.activeSource.toString() !== "" ? "" : root.activeGlyph
        size: root.iconDim
        color: root.contentColor
        reduceMotion: root.reduceMotion
    }

    MouseArea {
        id: iconMouse
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        property bool isHovered: false
        property bool hasKeyboardFocus: false

        onActiveFocusChanged: {
            if (!activeFocus) hasKeyboardFocus = false
        }
        onEntered: isHovered = true
        onExited: isHovered = false
        onCanceled: isHovered = false
        onPressed: hasKeyboardFocus = false
        onClicked: {
            isHovered = false
            if (root.checkable) {
                root.checked = !root.checked
                root.toggled(root.checked)
            }
            root.clicked()
        }
        Keys.onReturnPressed: {
            hasKeyboardFocus = true
            if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
            clicked(null)
        }
        Keys.onSpacePressed: {
            hasKeyboardFocus = true
            if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
            clicked(null)
        }
    }
}
