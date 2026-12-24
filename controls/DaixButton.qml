import QtQuick 2.12
import "../core"

Item {
    id: root

    // "elevated" | "filled" | "filledTonal" | "outlined" | "text"
    property string variant: "filled"
    // "extraSmall" | "small" | "medium" | "large" | "extraLarge"
    property string sizePreset: "medium"

    property string text: ""
    property string icon: ""
    property string glyph: ""
    property string checkedIcon: ""
    property string checkedGlyph: ""

    property bool toggleable: false
    property bool checked: false
    property bool disabled: false
    property bool mirrorInRtl: false
    property bool reduceMotion: DaixMotion.reduceMotion

    property int customHeight: -1
    property int minTouchHeight: DaixToken.dp(48)

    signal clicked()
    signal toggled(bool checked)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int resolvedHeight: {
        if (root.customHeight > 0) return root.customHeight
        if (root.sizePreset === "extraSmall") return DaixToken.dp(32)
        if (root.sizePreset === "small") return DaixToken.dp(36)
        if (root.sizePreset === "large") return DaixToken.dp(48)
        if (root.sizePreset === "extraLarge") return DaixToken.dp(56)
        return DaixToken.dp(40)
    }

    readonly property int resolvedIconSize: {
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixToken.dp(24)
        if (root.resolvedHeight >= DaixToken.dp(48)) return DaixToken.dp(20)
        return DaixToken.dp(18)
    }

    readonly property int iconTextGap: {
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixToken.dp(12)
        return DaixToken.dp(8)
    }

    readonly property int resolvedFontPixelSize: {
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixType.headlineSmall.pixelSize
        if (root.resolvedHeight >= DaixToken.dp(48)) return DaixType.titleMedium.pixelSize
        return DaixType.labelLarge.pixelSize
    }

    readonly property int resolvedFontWeight: {
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixType.headlineSmall.emphasizedWeight
        if (root.resolvedHeight >= DaixToken.dp(48)) return DaixType.titleMedium.emphasizedWeight
        return DaixType.labelLarge.emphasizedWeight
    }

    readonly property real resolvedLetterSpacing: {
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixType.headlineSmall.emphasizedLetterSpacing
        if (root.resolvedHeight >= DaixToken.dp(48)) return DaixType.titleMedium.emphasizedLetterSpacing
        return DaixType.labelLarge.emphasizedLetterSpacing
    }

    readonly property int leadingPadding: {
        if (root.variant === "text") return DaixToken.dp(12)
        if (!root.hasIcon) {
            if (root.resolvedHeight >= DaixToken.dp(56)) return DaixToken.dp(32)
            return DaixToken.dp(24)
        }
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixToken.dp(24)
        return DaixToken.dp(16)
    }

    readonly property int trailingPadding: {
        if (root.variant === "text") {
            return (root.hasIcon && root.hasLabel) ? DaixToken.dp(16) : DaixToken.dp(12)
        }
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixToken.dp(32)
        return DaixToken.dp(24)
    }

    readonly property string activeSource: {
        if (root.toggleable && root.checked && root.checkedIcon !== "") {
            return root.checkedIcon
        }
        return root.icon
    }

    readonly property string activeGlyph: {
        if (root.toggleable && root.checked && root.checkedGlyph !== "") {
            return root.checkedGlyph
        }
        return root.glyph
    }

    readonly property bool hasIcon: root.activeSource !== "" || root.activeGlyph !== ""
    readonly property bool hasLabel: root.text !== ""

    property bool isPressed: false
    property bool hasKeyboardFocus: false

    readonly property real pillRadius: root.resolvedHeight * 0.5
    readonly property real pressedRadius: {
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixToken.dp(16)
        if (root.resolvedHeight >= DaixToken.dp(48)) return DaixToken.dp(12)
        return DaixToken.dp(8)
    }
    readonly property real checkedRadius: {
        if (root.resolvedHeight >= DaixToken.dp(56)) return DaixToken.dp(16)
        return DaixToken.dp(12)
    }

    readonly property real targetRadius: {
        if (root.isPressed) return Math.min(pillRadius, pressedRadius)
        if (root.toggleable && root.checked) return Math.min(pillRadius, checkedRadius)
        return pillRadius
    }

    property real currentRadius: targetRadius
    Behavior on currentRadius {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 4.5
            damping: 0.32
            epsilon: 0.25
        }
    }

    readonly property color transparentSurface: Qt.rgba(
        DaixTheme.surfaceContainerLow.r,
        DaixTheme.surfaceContainerLow.g,
        DaixTheme.surfaceContainerLow.b,
        0.0
    )

    implicitWidth: Math.max(
        DaixToken.dp(64),
        labelMeasure.implicitWidth
            + (root.hasIcon ? (root.resolvedIconSize + (root.hasLabel ? root.iconTextGap : 0)) : 0)
            + root.leadingPadding
            + root.trailingPadding
    )
    implicitHeight: Math.max(root.minTouchHeight, root.resolvedHeight + DaixToken.dp(8))
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    readonly property color containerColor: {
        if (root.variant === "filled") {
            if (!root.toggleable) return DaixTheme.primary
            return root.checked ? DaixTheme.primary : DaixTheme.surfaceContainerHigh
        }
        if (root.variant === "filledTonal") {
            if (!root.toggleable) return DaixTheme.secondaryContainer
            return root.checked ? DaixTheme.secondaryContainer : DaixTheme.surfaceContainerHigh
        }
        if (root.variant === "elevated") {
            if (root.toggleable && root.checked) return DaixTheme.primaryContainer
            return DaixTheme.surfaceContainerLow
        }
        if (root.variant === "outlined") {
            if (root.toggleable && root.checked) return DaixTheme.secondaryContainer
            return root.transparentSurface
        }
        if (root.toggleable && root.checked) return DaixTheme.secondaryContainer
        return root.transparentSurface
    }

    readonly property color contentColor: {
        if (root.variant === "filled") {
            if (!root.toggleable) return DaixTheme.onPrimary
            return root.checked ? DaixTheme.onPrimary : DaixTheme.onSurfaceVariant
        }
        if (root.variant === "filledTonal") {
            if (!root.toggleable) return DaixTheme.onSecondaryContainer
            return root.checked ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
        }
        if (root.variant === "elevated") {
            if (root.toggleable && root.checked) return DaixTheme.onPrimaryContainer
            return DaixTheme.primary
        }
        if (root.variant === "outlined") {
            if (root.toggleable && root.checked) return DaixTheme.onSecondaryContainer
            return DaixTheme.primary
        }
        if (root.toggleable && root.checked) return DaixTheme.onSecondaryContainer
        return DaixTheme.primary
    }

    readonly property int borderThickness: {
        if (root.variant === "outlined") {
            if (root.toggleable && root.checked) return 0
            return DaixToken.dp(1)
        }
        if (root.variant === "elevated") return DaixToken.dp(1)
        return 0
    }

    readonly property color borderColorValue: {
        if (root.variant === "outlined") return DaixTheme.outlineVariant
        if (root.variant === "elevated") {
            return Qt.rgba(DaixTheme.outlineVariant.r, DaixTheme.outlineVariant.g, DaixTheme.outlineVariant.b, 0.25)
        }
        return "transparent"
    }

    function _trigger() {
        if (root.disabled) return
        if (root.toggleable) {
            root.checked = !root.checked
            root.toggled(root.checked)
        }
        root.clicked()
    }

    Text {
        id: labelMeasure
        visible: false
        text: root.text
        font.family: DaixType.bodyFamily
        font.pixelSize: root.resolvedFontPixelSize
        font.weight: root.resolvedFontWeight
        font.letterSpacing: root.resolvedLetterSpacing
    }

    readonly property int _focusGap: DaixToken.dp(2)
    readonly property int _focusStroke: DaixToken.dp(3)
    readonly property int _focusInset: _focusGap + _focusStroke

    Rectangle {
        id: focusRing
        visible: btnMouse.activeFocus && root.hasKeyboardFocus && !root.isPressed && !root.disabled
        x: (parent.width - buttonBody.width) * 0.5 - root._focusInset
        y: (parent.height - buttonBody.height) * 0.5 - root._focusInset
        width: buttonBody.width + root._focusInset * 2
        height: buttonBody.height + root._focusInset * 2
        radius: buttonBody.radius + root._focusInset
        color: "transparent"
        border.width: root._focusStroke
        border.color: DaixTheme.secondary
        z: 2
    }

    Rectangle {
        id: buttonBody
        anchors.centerIn: parent
        width: root.width
        height: root.resolvedHeight
        radius: root.currentRadius
        color: root.containerColor
        border.width: root.borderThickness
        border.color: root.borderColorValue

        Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                easing.type: DaixMotion.active.effectsFast.easingType
            }
        }

        // State layer (hover / pressed) — сбрасывается после клика
        Rectangle {
            anchors.fill: parent
            radius: buttonBody.radius
            color: root.contentColor
            opacity: {
                if (root.disabled) return 0.0
                if (root.isPressed) return DaixToken.pressedOpacity
                if (btnMouse.isHovered) return DaixToken.hoverOpacity
                return 0.0
            }
            Behavior on opacity {
                enabled: !root.reduceMotion
                NumberAnimation {
                    duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                    easing.type: DaixMotion.active.effectsFast.easingType
                }
            }
        }


                Row {
                anchors.centerIn: parent
                width: Math.max(0, parent.width - root.leadingPadding - root.trailingPadding)
                spacing: root.iconTextGap
                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                DaixIcon {
                id: btnIcon
                visible: root.hasIcon
                anchors.verticalCenter: parent.verticalCenter
                size: root.resolvedIconSize
                source: root.activeSource
                glyph: root.activeGlyph
                color: root.contentColor
                mirrorInRtl: root.mirrorInRtl
                reduceMotion: root.reduceMotion
                }
                Text {
                id: btnLabel
                visible: root.hasLabel
                anchors.verticalCenter: parent.verticalCenter
                width: root.hasIcon
                ? Math.max(0, parent.width - root.resolvedIconSize - root.iconTextGap)
                : parent.width
                horizontalAlignment: Text.AlignHCenter
                text: root.text
                color: root.contentColor
                font.family: DaixType.bodyFamily
                font.pixelSize: root.resolvedFontPixelSize
                font.weight: root.resolvedFontWeight
                font.letterSpacing: root.resolvedLetterSpacing
                maximumLineCount: 1
                elide: Text.ElideRight
                }
                }
                }
    MouseArea {
        id: btnMouse
        anchors.fill: parent
        enabled: !root.disabled
        hoverEnabled: true
        property bool isHovered: false

        onEntered: isHovered = true
        onExited: {
            isHovered = false
            root.isPressed = false
        }
        onPressed: {
            root.hasKeyboardFocus = false
            root.isPressed = true
        }
        onReleased: {
            root.isPressed = false
        }
        onCanceled: {
            isHovered = false
            root.isPressed = false
        }
        onClicked: {
            isHovered = false
            root._trigger()
        }

                Keys.onReturnPressed: {
                root.hasKeyboardFocus = true
                if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                root._trigger()
                }
                Keys.onSpacePressed: {
                root.hasKeyboardFocus = true
                if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                root._trigger()
                }
                }
                }
