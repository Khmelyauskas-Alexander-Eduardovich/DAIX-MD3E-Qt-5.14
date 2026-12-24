import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    // Официальные цветовые роли M3E:
    // "primaryContainer" | "secondaryContainer" | "tertiaryContainer" | "surface" | "primary" | "secondary" | "tertiary"
    property string variant: "primaryContainer"
    // Официальные размеры M3E FAB: "standard" (56dp) | "medium" (80dp) | "large" (96dp) (+ legacy "small" 40dp)
    property string sizeVariant: "standard"
    property alias size: root.sizeVariant

    property string text: ""
    property string icon: ""
    property string glyph: ""
    property bool expanded: true
    property bool lowered: false
    property bool menuOpen: false
    property var menuItems: []
    property bool disabled: false
    property bool mirrorInRtl: false
    property bool reduceMotion: DaixMotion.reduceMotion

    property int minTouchHeight: DaixToken.dp(48)

    signal clicked()
    signal menuItemClicked(int index, var itemData)
    signal menuToggled(bool open)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool hasIcon: root.icon !== "" || root.glyph !== ""
    readonly property bool hasMenu: root.menuItems && root.menuItems.length !== undefined && root.menuItems.length > 0
    readonly property bool isMenuActive: root.hasMenu && root.menuOpen
    readonly property bool isExtendedActive: !root.isMenuActive && root.expanded && root.text !== ""

    // Геометрия по официальным спецификациям Material 3 Expressive FAB
    readonly property int fabHeight: {
        if (root.isMenuActive) return DaixToken.dp(56)
        if (root.sizeVariant === "small") return DaixToken.dp(40)
        if (root.sizeVariant === "medium") return DaixToken.dp(80)
        if (root.sizeVariant === "large") return DaixToken.dp(96)
        return DaixToken.dp(56)
    }

    readonly property int fabIconSize: {
        if (root.isMenuActive) return DaixToken.dp(24)
        if (root.sizeVariant === "small") return DaixToken.dp(20)
        if (root.sizeVariant === "medium") return DaixToken.dp(28)
        if (root.sizeVariant === "large") return DaixToken.dp(36)
        return DaixToken.dp(24)
    }

    readonly property int horizontalPad: {
        if (root.sizeVariant === "large") return DaixToken.dp(28)
        if (root.sizeVariant === "medium") return DaixToken.dp(20)
        return DaixToken.dp(16)
    }

    readonly property int iconTextGap: {
        if (root.sizeVariant === "large") return DaixToken.dp(16)
        return DaixToken.dp(12)
    }

    // Каноничный морфинг углов M3E (без scale!)
    readonly property int restRadius: {
        if (root.isMenuActive) return root.fabHeight * 0.5
        if (root.sizeVariant === "small") return DaixToken.radiusMd // 12 dp
        if (root.sizeVariant === "medium") return DaixToken.dp(20)  // 20 dp
        if (root.sizeVariant === "large") return DaixToken.radiusXl  // 28 dp
        return DaixToken.radiusLg                                    // 16 dp ("standard")
    }

    readonly property int pressedRadius: {
        if (root.isMenuActive) return root.fabHeight * 0.5
        if (root.sizeVariant === "medium" || root.sizeVariant === "large") return DaixToken.radiusLg // 16 dp
        if (root.sizeVariant === "small") return DaixToken.radiusXs // 8 dp
        return DaixToken.radiusMd                                   // 12 dp ("standard")
    }

    property bool fabPressed: false

    readonly property real targetRadius: (root.fabPressed && !root.disabled) ? root.pressedRadius : root.restRadius
    property real animRadius: targetRadius
    Behavior on animRadius {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 4.8
            damping: 0.36
            epsilon: 0.25
        }
    }

    // Морфинг ширины Collapsed <-> Extended
    property real expandProgress: root.isExtendedActive ? 1.0 : 0.0
    Behavior on expandProgress {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 4.5
            damping: 0.38
            epsilon: 0.005
        }
    }

    readonly property real clampedExpand: Math.max(0.0, Math.min(1.06, root.expandProgress))

    readonly property int fullExpandedWidth: {
        var iconPart = root.hasIcon ? (root.fabIconSize + root.iconTextGap) : 0
        return Math.max(root.fabHeight, Math.round(root.horizontalPad * 2 + iconPart + fabLabelMeasure.implicitWidth))
    }

    readonly property real currentWidth: root.fabHeight + (root.fullExpandedWidth - root.fabHeight) * clampedExpand

    readonly property color containerColor: {
        if (root.disabled) return DaixTheme.surfaceContainerHighest
        if (root.isMenuActive) {
            if (root.variant === "tertiary" || root.variant === "tertiaryContainer") return DaixTheme.tertiary
            if (root.variant === "secondary" || root.variant === "secondaryContainer") return DaixTheme.secondary
            return DaixTheme.primary
        }
        if (root.variant === "surface") return DaixTheme.surfaceContainerHigh
        if (root.variant === "primary") return DaixTheme.primary
        if (root.variant === "secondary") return DaixTheme.secondaryContainer
        if (root.variant === "tertiary") return DaixTheme.tertiaryContainer
        return DaixTheme.primaryContainer
    }

    readonly property color contentColor: {
        if (root.disabled) return DaixTheme.onSurfaceVariant
        if (root.isMenuActive) {
            if (root.variant === "tertiary" || root.variant === "tertiaryContainer") return DaixTheme.onTertiary
            if (root.variant === "secondary" || root.variant === "secondaryContainer") return DaixTheme.onSecondary
            return DaixTheme.onPrimary
        }
        if (root.variant === "surface") return DaixTheme.primary
        if (root.variant === "primary") return DaixTheme.onPrimary
        if (root.variant === "secondary") return DaixTheme.onSecondaryContainer
        if (root.variant === "tertiary") return DaixTheme.onTertiaryContainer
        return DaixTheme.onPrimaryContainer
    }

    property real menuProgress: root.isMenuActive ? 1.0 : 0.0
    Behavior on menuProgress {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 4.5
            damping: 0.40
            epsilon: 0.005
        }
    }

    implicitWidth: Math.max(root.minTouchHeight, Math.round(root.currentWidth) + DaixToken.dp(8))
    implicitHeight: Math.max(root.minTouchHeight, root.fabHeight + DaixToken.dp(8))
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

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

    function _menuItemAt(idx) {
        if (!root.menuItems || idx < 0 || idx >= root.menuItems.length) return null
        return root.menuItems[idx]
    }

    function _menuLabel(item) {
        if (!item) return ""
        if (typeof item === "string") return item
        if (item.label !== undefined) return String(item.label)
        if (item.text !== undefined) return String(item.text)
        return ""
    }

    function _menuIconValue(item) {
        if (!item || typeof item === "string") return ""
        if (item.glyph !== undefined) return String(item.glyph)
        if (item.icon !== undefined) return String(item.icon)
        return ""
    }

    function _triggerMain() {
        if (root.disabled) return
        if (root.hasMenu) {
            root.menuOpen = !root.menuOpen
            root.menuToggled(root.menuOpen)
        }
        root.clicked()
    }

    Text {
        id: fabLabelMeasure
        visible: false
        text: root.text
        font.family: DaixType.bodyFamily
        font.pixelSize: root.sizeVariant === "large"
            ? DaixType.headlineSmall.pixelSize
            : (root.sizeVariant === "medium" ? DaixType.titleMedium.pixelSize : DaixType.labelLarge.pixelSize)
        font.weight: DaixType.labelLarge.emphasizedWeight
        font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
    }

    // Выпадающее M3E FAB Menu (пилюли 56 dp над кнопкой)
    Column {
        id: fabMenuCol
        visible: root.hasMenu && root.menuProgress > 0.01
        anchors.bottom: fabHost.top
        anchors.bottomMargin: DaixToken.dp(12)
        x: root.isRtl ? (parent.width - width) : 0
        spacing: DaixToken.dp(8)
        opacity: Math.max(0.0, Math.min(1.0, root.menuProgress))
        z: 5
        transform: Translate {
            y: DaixToken.dp(16) * (1.0 - Math.max(0.0, Math.min(1.08, root.menuProgress)))
        }

        Repeater {
            model: root.hasMenu ? root.menuItems.length : 0
            delegate: Item {
                readonly property var mData: root._menuItemAt(index)
                readonly property string mLabel: root._menuLabel(mData)
                readonly property string mRawIcon: root._menuIconValue(mData)
                width: Math.max(DaixToken.dp(160), mRow.implicitWidth + DaixToken.dp(40))
                height: DaixToken.dp(56)

                DaixRectangle {
                    anchors.fill: parent
                    fillColor: DaixTheme.secondaryContainer
                    stateLayerColor: DaixTheme.onSecondaryContainer
                    stateLayerOpacity: {
                        if (mMouse.pressed) return DaixToken.pressedOpacity
                        if (mMouse.isHovered) return DaixToken.hoverOpacity
                        return 0.0
                    }
                    topLeftRadius: height * 0.5
                    topRightRadius: height * 0.5
                    bottomLeftRadius: height * 0.5
                    bottomRightRadius: height * 0.5
                    }
                    Row {
                    id: mRow
                    anchors.centerIn: parent
                    spacing: DaixToken.dp(12)
                    layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                    DaixIcon {
                    visible: mRawIcon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    size: DaixToken.dp(24)
                    source: root._isIconUrl(mRawIcon) ? mRawIcon : ""
                    glyph: root._isIconUrl(mRawIcon) ? "" : mRawIcon
                    color: DaixTheme.onSecondaryContainer
                    reduceMotion: root.reduceMotion
                    }
                    Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: mLabel
                    color: DaixTheme.onSecondaryContainer
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
                    }
                    }
                    MouseArea {
                    id: mMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                    isHovered = false
                    root.menuOpen = false
                    root.menuToggled(false)
                    root.menuItemClicked(index, mData)
                    }
                    }
                    }
                    }
                    }
                    Item {
                    id: fabHost
                    anchors.centerIn: parent
                    width: root.currentWidth
                    height: root.fabHeight
                    // Мягкая elevation-тень M3E (без scale!)
                    Repeater {
                    model: !root.disabled ? (root.lowered ? 1 : 3) : 0
                    Rectangle {
                    readonly property real spread: DaixToken.dp((index + 1) * 1.5)
                    readonly property real yOffset: DaixToken.dp(index + 1)
                    x: -spread * 0.5
                    y: yOffset
                    width: fabHost.width + spread
                    height: fabHost.height + spread * 0.4
                    radius: root.animRadius + spread * 0.5
                    color: DaixTheme.shadow
                    opacity: {
                    var base = root.fabPressed ? 0.05 : 0.09
                    return (DaixTheme.darkMode ? base * 1.5 : base) / (index + 1)
                    }
                    }
                    }
                    // Фокус-ринг M3 Accessibility
                    Rectangle {
                    visible: fabMouse.hasKeyboardFocus && !root.fabPressed && !root.disabled
                    x: -DaixToken.dp(5)
                    y: -DaixToken.dp(5)
                    width: parent.width + DaixToken.dp(10)
                    height: parent.height + DaixToken.dp(10)
                    radius: root.animRadius + DaixToken.dp(5)
                    color: "transparent"
                    border.width: DaixToken.dp(3)
                    border.color: DaixTheme.secondary
                    }
                    // Аппаратный контейнер FAB на DaixRectangle (морфится только радиус углов и ширина, без scale!)
                    DaixRectangle {
                    id: fabBody
                    anchors.fill: parent
                    fillColor: root.containerColor
                    stateLayerColor: root.contentColor
                    stateLayerOpacity: {
                    if (root.disabled) return 0.0
                    if (root.fabPressed) return DaixToken.pressedOpacity
                    if (fabMouse.isHovered) return DaixToken.hoverOpacity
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
                    DaixIcon {
                    visible: root.hasIcon
                    anchors.verticalCenter: parent.verticalCenter
                    readonly property real collapsedX: (root.fabHeight - root.fabIconSize) * 0.5
                    readonly property real expandedX: root.isRtl
                    ? (fabBody.width - root.horizontalPad - root.fabIconSize)
                    : root.horizontalPad
                    readonly property real t: Math.max(0.0, Math.min(1.0, root.expandProgress))
                    x: collapsedX + (expandedX - collapsedX) * t
                    size: root.fabIconSize
                    source: root.icon
                    glyph: root.glyph
                    color: root.contentColor
                    mirrorInRtl: root.mirrorInRtl
                    reduceMotion: root.reduceMotion
                    rotation: (root.isMenuActive && root.glyph === "+") ? 45 : 0
                    Behavior on rotation {
                    enabled: !root.reduceMotion
                    SpringAnimation {
                    spring: 4.5
                    damping: 0.35
                    epsilon: 0.5
                    }
                    }
                    }
                    Text {
                    visible: root.expandProgress > 0.12 && root.text !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    x: root.isRtl
                    ? root.horizontalPad
                    : (root.horizontalPad + (root.hasIcon ? (root.fabIconSize + root.iconTextGap) : 0))
                    width: Math.max(0, fabBody.width - root.horizontalPad * 2 - (root.hasIcon ? (root.fabIconSize + root.iconTextGap) : 0))
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.text
                    color: root.contentColor
                    opacity: Math.max(0.0, Math.min(1.0, (root.expandProgress - 0.12) / 0.88))
                    font.family: DaixType.bodyFamily
                    font.pixelSize: root.sizeVariant === "large"
                    ? DaixType.headlineSmall.pixelSize
                    : (root.sizeVariant === "medium" ? DaixType.titleMedium.pixelSize : DaixType.labelLarge.pixelSize)
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
                    elide: Text.ElideRight
                    }
                    }
                    MouseArea {
                    id: fabMouse
                    anchors.fill: parent
                    enabled: !root.disabled
                    hoverEnabled: true
                    property bool isHovered: false
                    property bool hasKeyboardFocus: false
                    onActiveFocusChanged: {
                    if (!activeFocus) hasKeyboardFocus = false
                    }
                    onEntered: isHovered = true
                    onExited: {
                    isHovered = false
                    root.fabPressed = false
                    }
                    onPressed: {
                    hasKeyboardFocus = false
                    root.fabPressed = true
                    }
                    onReleased: {
                    root.fabPressed = false
                    }
                    onCanceled: {
                    isHovered = false
                    root.fabPressed = false
                    }
                    onClicked: {
                    isHovered = false
                    root._triggerMain()
                    }
                    Keys.onReturnPressed: {
                    hasKeyboardFocus = true
                    root._triggerMain()
                    }
                    Keys.onSpacePressed: {
                    hasKeyboardFocus = true
                    root._triggerMain()
                    }
                    }
                    }
                    }
