import QtQuick 2.12
import "../core"

Item {
    id: root

    // Тип чипа ("assist" | "filter" | "input" | "suggestion") и состояния M3 / M3E
    property string variant: "filter"
    property string label: ""
    property string leadingIcon: ""
    property string trailingIcon: ""
    property string avatarText: ""
    property url avatarSource: ""
    property string selectedIcon: "✓"

    property bool selected: false
    property bool elevated: false
    property bool closable: false
    property bool disabled: false
    property bool pill: false
    property bool reduceMotion: DaixMotion.reduceMotion

    signal clicked()
    signal toggled(bool selected)
    signal closeClicked()

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool isFilter: root.variant === "filter"
    readonly property bool isInput: root.variant === "input"
    readonly property bool isSelectable: root.isFilter || root.isInput
    readonly property bool isSelectedState: root.isSelectable && root.selected
    readonly property bool showCloseButton: root.closable || (root.isInput && root.trailingIcon !== "")
    readonly property string effectiveTrailingIcon: root.trailingIcon !== ""
        ? root.trailingIcon
        : (root.closable ? "✕" : "")

    readonly property int chipHeight: DaixToken.dp(32)
    readonly property int minTouchHeight: DaixToken.dp(48)
    readonly property real chipRadius: root.pill ? (chipHeight * 0.5) : DaixToken.radiusSm

    readonly property bool hasAvatar: root.isInput && (root.avatarSource.toString() !== "" || root.avatarText !== "") && !(root.isFilter && root.isSelectedState)
    readonly property bool wantLeadingVisual: {
        if (root.hasAvatar) return true
        if (root.leadingIcon !== "") return true
        if (root.isFilter && root.isSelectedState && root.selectedIcon !== "") return true
        return false
    }

    readonly property string effectiveLeadingGlyph: {
        if (root.isFilter && root.isSelectedState && root.selectedIcon !== "") return root.selectedIcon
        return root.leadingIcon
    }

    // Пружинное раскрытие слота ведущей иконки / галочки ✓ (M3E Spatial Fast)
    property real leadingFactor: wantLeadingVisual ? 1.0 : 0.0
    Behavior on leadingFactor {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 4.8
            damping: 0.38
            epsilon: 0.01
        }
    }
    readonly property real clampedLeading: Math.max(0.0, Math.min(1.06, leadingFactor))
    readonly property bool showLeadingSlot: leadingFactor > 0.02

    // Геометрия по спекам M3 (Avatar 24dp с отступом 4dp; Icon 18dp с отступом 8dp; без иконки 16dp)
    readonly property int baseLeftPad: {
        if (!showLeadingSlot) return DaixToken.dp(16)
        return root.hasAvatar ? DaixToken.dp(4) : DaixToken.dp(8)
    }
    readonly property int baseRightPad: root.showCloseButton ? DaixToken.dp(8) : DaixToken.dp(16)
    readonly property int padLeft: root.isRtl ? baseRightPad : baseLeftPad
    readonly property int padRight: root.isRtl ? baseLeftPad : baseRightPad

    readonly property int leadingBaseW: root.hasAvatar ? DaixToken.dp(24) : DaixToken.dp(18)
    readonly property int leadingSlotW: Math.round(leadingBaseW * clampedLeading)
    readonly property int leadingGap: (showLeadingSlot && root.label !== "") ? Math.round(DaixToken.dp(8) * Math.min(1.0, leadingFactor)) : 0
    readonly property int trailingSlotW: root.showCloseButton ? DaixToken.dp(18) : 0
    readonly property int trailingGap: (root.showCloseButton && root.label !== "") ? DaixToken.dp(8) : 0

    readonly property int computedChipWidth: Math.max(
        DaixToken.dp(48),
        padLeft + leadingSlotW + leadingGap + (root.label !== "" ? labelMeasure.implicitWidth : 0) + trailingGap + trailingSlotW + padRight
    )

    implicitWidth: Math.max(DaixToken.dp(48), computedChipWidth + DaixToken.dp(4))
    implicitHeight: root.minTouchHeight
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    property bool pressedDown: false

    // Цветовые пары M3 + M3E
    readonly property color containerColor: {
        if (root.isSelectedState) return DaixTheme.secondaryContainer
        if (root.elevated) return DaixTheme.surfaceContainerLow
        return "transparent"
    }

    readonly property color fgColor: root.isSelectedState
        ? DaixTheme.onSecondaryContainer
        : DaixTheme.onSurface

    readonly property color iconColor: {
        if (root.isSelectedState) return DaixTheme.onSecondaryContainer
        if (root.variant === "assist" || root.variant === "suggestion") return DaixTheme.primary
        return DaixTheme.onSurfaceVariant
    }

    readonly property int borderWidthPx: (root.isSelectedState || root.elevated) ? 0 : DaixToken.dp(1)
    readonly property color borderColor: (root.isSelectedState || root.elevated) ? "transparent" : DaixTheme.outlineVariant

    function _isIconUrl(val) {
        if (!val) return false
        var s = String(val)
        return s.indexOf("://") !== -1
            || s.indexOf("qrc:") === 0
            || s.indexOf("/") === 0
            || s.indexOf("./") === 0
            || s.indexOf("../") === 0
            || s.indexOf(".svg") !== -1
            || s.indexOf(".png") !== -1
    }

    function _activateChip() {
        if (root.disabled) return
        if (root.isSelectable) {
            root.selected = !root.selected
            root.toggled(root.selected)
        }
        root.clicked()
    }

    function _triggerClose() {
        if (root.disabled || !root.showCloseButton) return
        root.closeClicked()
    }

    Text {
        id: labelMeasure
        visible: false
        text: root.label
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.labelLarge.pixelSize
        font.weight: root.isSelectedState
            ? DaixType.labelLarge.emphasizedWeight
            : DaixType.labelLarge.fontWeight
        font.letterSpacing: root.isSelectedState
            ? DaixType.labelLarge.emphasizedLetterSpacing
            : DaixType.labelLarge.letterSpacing
    }

    // Elevation-тень для elevated: true (M3 Level 1)
    Repeater {
        model: (root.elevated && !root.isSelectedState && !root.disabled) ? 2 : 0
        Rectangle {
            readonly property real spread: DaixToken.dp((index + 1) * 1.1)
            readonly property real yOffset: DaixToken.dp((index + 1) * 0.8)
            x: (root.width - chipBox.width - spread) * 0.5
            y: (root.height - chipBox.height) * 0.5 + yOffset
            width: chipBox.width + spread
            height: chipBox.height + spread * 0.3
            radius: root.chipRadius + spread * 0.5
            color: DaixTheme.shadow
            opacity: (DaixTheme.darkMode ? 0.14 : 0.08) / (index + 1)
        }
    }

    // Фокус-ринг M3 Accessibility (3 dp secondary + 2 dp offset)
    Rectangle {
        visible: (chipMouse.hasKeyboardFocus || closeMouse.hasKeyboardFocus) && !root.pressedDown && !root.disabled
        x: (parent.width - chipBox.width) * 0.5 - DaixToken.dp(5)
        y: (parent.height - chipBox.height) * 0.5 - DaixToken.dp(5)
        width: chipBox.width + DaixToken.dp(10)
        height: chipBox.height + DaixToken.dp(10)
        radius: root.chipRadius + DaixToken.dp(5)
        color: "transparent"
        border.width: DaixToken.dp(3)
        border.color: DaixTheme.secondary
    }

    // Визуальный контейнер чипа высотой 32 dp внутри touch-зоны 48 dp
    Rectangle {
        id: chipBox
        anchors.centerIn: parent
        width: Math.min(parent.width - DaixToken.dp(4), root.computedChipWidth)
        height: root.chipHeight
        radius: root.chipRadius
        color: root.containerColor
        border.width: root.borderWidthPx
        border.color: root.borderColor

        Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                easing.type: DaixMotion.active.effectsFast.easingType
            }
        }

        // State layer (hover / pressed)
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            color: root.fgColor
            opacity: {
                if (root.disabled) return 0.0
                if (root.pressedDown) return DaixToken.pressedOpacity
                if (chipMouse.isHovered || closeMouse.isHovered) return DaixToken.hoverOpacity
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
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: root.padLeft
            anchors.rightMargin: root.padRight
            spacing: DaixToken.dp(8)
            layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

            // Ведущий аватар (24 dp) или иконка / галочка ✓ (18 dp) с пружинным раскрытием
            Item {
                visible: root.showLeadingSlot
                width: root.leadingSlotW
                height: root.hasAvatar ? DaixToken.dp(24) : DaixToken.dp(18)
                anchors.verticalCenter: parent.verticalCenter
                opacity: Math.max(0.0, Math.min(1.0, root.leadingFactor))
                scale: 0.65 + 0.35 * root.clampedLeading

                Rectangle {
                    visible: root.hasAvatar
                    anchors.centerIn: parent
                    width: DaixToken.dp(24)
                    height: DaixToken.dp(24)
                    radius: width * 0.5
                    color: DaixTheme.primaryContainer
                    clip: true
                    Image {
                    visible: root.avatarSource.toString() !== ""
                    anchors.fill: parent
                    source: root.avatarSource
                    fillMode: Image.PreserveAspectCrop
                    }
                    Text {
                    visible: root.avatarSource.toString() === "" && root.avatarText !== ""
                    anchors.centerIn: parent
                    text: root.avatarText.length > 0 ? root.avatarText.charAt(0).toUpperCase() : ""
                    color: DaixTheme.onPrimaryContainer
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelSmall.pixelSize
                    font.weight: DaixType.labelSmall.emphasizedWeight
                    }
                    }
                    DaixIcon {
                    visible: !root.hasAvatar && root.effectiveLeadingGlyph !== ""
                    anchors.centerIn: parent
                    size: DaixToken.dp(18)
                    source: root._isIconUrl(root.effectiveLeadingGlyph) ? root.effectiveLeadingGlyph : ""
                    glyph: root._isIconUrl(root.effectiveLeadingGlyph) ? "" : root.effectiveLeadingGlyph
                    color: root.iconColor
                    reduceMotion: root.reduceMotion
                    }
                    }
                    // Текстовая подпись чипа (labelLarge)
                    Text {
                    visible: root.label !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(
                    0,
                    parent.width
                    - (root.showLeadingSlot ? (root.leadingSlotW + DaixToken.dp(8)) : 0)
                    - (root.showCloseButton ? (root.trailingSlotW + DaixToken.dp(8)) : 0)
                    )
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.label
                    color: root.fgColor
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: root.isSelectedState
                    ? DaixType.labelLarge.emphasizedWeight
                    : DaixType.labelLarge.fontWeight
                    font.letterSpacing: root.isSelectedState
                    ? DaixType.labelLarge.emphasizedLetterSpacing
                    : DaixType.labelLarge.letterSpacing
                    elide: Text.ElideRight
                    }
                    // Ведомая иконка / кнопка закрытия (18 dp визуально, расширенная зона клика)
                    Item {
                    visible: root.showCloseButton
                    width: DaixToken.dp(18)
                    height: DaixToken.dp(18)
                    anchors.verticalCenter: parent.verticalCenter
                    Rectangle {
                    anchors.centerIn: parent
                    width: DaixToken.dp(22)
                    height: DaixToken.dp(22)
                    radius: width * 0.5
                    color: root.fgColor
                    opacity: closeMouse.pressed ? DaixToken.pressedOpacity : (closeMouse.isHovered ? DaixToken.hoverOpacity : 0.0)
                    }
                    DaixIcon {
                    anchors.centerIn: parent
                    size: DaixToken.dp(18)
                    source: root._isIconUrl(root.effectiveTrailingIcon) ? root.effectiveTrailingIcon : ""
                    glyph: root._isIconUrl(root.effectiveTrailingIcon) ? "" : root.effectiveTrailingIcon
                    color: root.iconColor
                    reduceMotion: root.reduceMotion
                    }
                    MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    anchors.margins: -DaixToken.dp(8)
                    enabled: !root.disabled && root.showCloseButton
                    hoverEnabled: true
                    property bool isHovered: false
                    property bool hasKeyboardFocus: false
                    onActiveFocusChanged: if (!activeFocus) hasKeyboardFocus = false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onPressed: hasKeyboardFocus = false
                    Keys.onReturnPressed: {
                    hasKeyboardFocus = true
                    root._triggerClose()
                    }
                    Keys.onSpacePressed: {
                    hasKeyboardFocus = true
                    root._triggerClose()
                    }
                    onClicked: {
                    isHovered = false
                    root._triggerClose()
                    }
                    }
                    }
                    }
                    }
                    // Основная зона клика по чипу на весь 48 dp touch-контейнер
                    MouseArea {
                    id: chipMouse
                    anchors.fill: parent
                    enabled: !root.disabled
                    hoverEnabled: true
                    z: -1
                    property bool isHovered: false
                    property bool hasKeyboardFocus: false
                    onActiveFocusChanged: if (!activeFocus) hasKeyboardFocus = false
                    onEntered: isHovered = true
                    onExited: {
                    isHovered = false
                    root.pressedDown = false
                    }
                    onCanceled: {
                    isHovered = false
                    root.pressedDown = false
                    }
                    onPressed: {
                    hasKeyboardFocus = false
                    root.pressedDown = true
                    }
                    onReleased: root.pressedDown = false
                    onClicked: {
                    isHovered = false
                    root._activateChip()
                    }
                    Keys.onReturnPressed: {
                    hasKeyboardFocus = true
                    root._activateChip()
                    }
                    Keys.onSpacePressed: {
                    hasKeyboardFocus = true
                    root._activateChip()
                    }
                    Keys.onPressed: {
                    if ((event.key === Qt.Key_Delete || event.key === Qt.Key_Backspace) && root.showCloseButton) {
                    root._triggerClose()
                    event.accepted = true
                    }
                    }
                    }
                    }
