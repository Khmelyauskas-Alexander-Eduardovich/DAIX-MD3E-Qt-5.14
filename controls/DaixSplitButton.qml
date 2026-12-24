import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    property string variant: "filled"
    property string sizeVariant: "medium"

    property string text: ""
    property string leadingIcon: ""
    property string menuIcon: "▾"
    property var menuModel: []
    property var menuItems: []
    property bool menuOpen: false
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    property string labelRole: "label"
    property string iconRole: "icon"
    property string valueRole: "value"
    property string disabledRole: "disabled"

    signal clicked()
    signal menuToggled(bool open)
    signal menuItemTriggered(int index, var itemData)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int visualHeight: {
        if (sizeVariant === "extraSmall") return DaixToken.dp(32)
        if (sizeVariant === "small") return DaixToken.dp(40)
        if (sizeVariant === "medium") return DaixToken.dp(48)
        if (sizeVariant === "large") return DaixToken.dp(56)
        if (sizeVariant === "extraLarge") return DaixToken.dp(136)
        return DaixToken.dp(48)
    }

    readonly property int minTouchHeight: DaixToken.dp(48)
    readonly property int effectiveHeight: Math.max(visualHeight, minTouchHeight)
    readonly property int gap: DaixToken.dp(2)

    readonly property int arrowIconSize: {
        if (sizeVariant === "large" || sizeVariant === "extraLarge") return DaixToken.dp(24)
        return DaixToken.dp(20)
    }

    readonly property int menuButtonWidth: {
        if (sizeVariant === "extraSmall") return DaixToken.dp(36)
        if (sizeVariant === "small") return DaixToken.dp(40)
        if (sizeVariant === "medium") return DaixToken.dp(48)
        if (sizeVariant === "large") return DaixToken.dp(56)
        if (sizeVariant === "extraLarge") return DaixToken.dp(72)
        return DaixToken.dp(48)
    }

    readonly property real outerRadius: Math.round(visualHeight * 0.5)
    readonly property real innerGapRadius: DaixToken.dp(4)

    readonly property real pressOuterRadius: {
        if (sizeVariant === "extraSmall" || sizeVariant === "small") return DaixToken.dp(8)
        if (sizeVariant === "medium") return DaixToken.dp(12)
        return DaixToken.dp(16)
    }

    readonly property var effectiveMenuModel: {
        if (menuModel && ((menuModel.count !== undefined && menuModel.count > 0) || (menuModel.length !== undefined && menuModel.length > 0))) {
            return menuModel
        }
        return menuItems || []
    }

    readonly property int menuCount: {
        var m = effectiveMenuModel
        if (!m) return 0
        if (m.count !== undefined) return m.count
        if (m.length !== undefined) return m.length
        return 0
    }

    readonly property color primaryFill: {
        if (variant === "tonal") return DaixTheme.secondaryContainer
        if (variant === "elevated") return DaixTheme.surfaceContainerLow
        if (variant === "outlined" || variant === "standard") return "transparent"
        return DaixTheme.primary
    }

    readonly property color primaryContent: {
        if (variant === "tonal") return DaixTheme.onSecondaryContainer
        if (variant === "elevated") return DaixTheme.primary
        if (variant === "outlined" || variant === "standard") return DaixTheme.primary
        return DaixTheme.onPrimary
    }

    readonly property color menuFill: root.menuOpen ? DaixTheme.secondaryContainer : primaryFill
    readonly property color menuContent: root.menuOpen ? DaixTheme.onSecondaryContainer : primaryContent
    readonly property color borderColor: (variant === "outlined") ? DaixTheme.outline : "transparent"
    readonly property real borderWidthPx: (variant === "outlined") ? DaixToken.dp(1) : 0

    property real primaryPressT: (primaryMouse.pressed && !root.disabled) ? 1.0 : 0.0
    Behavior on primaryPressT {
        enabled: !root.reduceMotion
        SpringAnimation { spring: 4.8; damping: 0.38; epsilon: 0.01 }
    }

    property real menuPressT: (menuBtnMouse.pressed && !root.disabled) ? 1.0 : 0.0
    Behavior on menuPressT {
        enabled: !root.reduceMotion
        SpringAnimation { spring: 4.8; damping: 0.38; epsilon: 0.01 }
    }

    property real menuOpenT: (root.menuOpen && !root.disabled) ? 1.0 : 0.0
    Behavior on menuOpenT {
        enabled: !root.reduceMotion
        SpringAnimation { spring: 4.8; damping: 0.38; epsilon: 0.01 }
    }

    readonly property real arrowAngle: -180.0 * root.menuOpenT

    implicitWidth: Math.max(
        DaixToken.dp(156),
        primaryLabelMetrics.implicitWidth + menuButtonWidth + gap + DaixToken.dp(56)
    )
    implicitHeight: root.effectiveHeight
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    TextMetrics {
        id: primaryLabelMetrics
        text: root.text
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.labelLarge.pixelSize
        font.weight: DaixType.labelLarge.emphasizedWeight
        font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
    }

    function _menuAt(idx) {
        var m = root.effectiveMenuModel
        if (!m || idx < 0 || idx >= menuCount) return null
        if (typeof m.get === "function") return m.get(idx)
        return m[idx]
    }

    function _menuRole(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") return role === root.labelRole ? item : fallback
        if (item[role] !== undefined) return item[role]
        if (role === "label" && item.text !== undefined) return item.text
        if (role === "icon" && item.glyph !== undefined) return item.glyph
        return fallback
    }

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

    function toggleMenu() {
        if (root.disabled) return
        root.menuOpen = !root.menuOpen
        root.menuToggled(root.menuOpen)
    }

    function closeMenu() {
        if (!root.menuOpen) return
        root.menuOpen = false
        root.menuToggled(false)
    }

    Row {
        id: splitRow
        anchors.left: parent.left
        anchors.right: parent.right
        y: (root.effectiveHeight - root.visualHeight) * 0.5
        height: root.visualHeight
        spacing: root.gap
        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

        // Главный сегмент кнопки на аппаратном DaixRectangle
        Item {
            id: primarySeg
            width: Math.max(DaixToken.dp(64), parent.width - root.menuButtonWidth - root.gap)
            height: root.visualHeight

            readonly property real outerR: root.outerRadius + (root.pressOuterRadius - root.outerRadius) * root.primaryPressT

            DaixRectangle {
                anchors.fill: parent
                fillColor: root.primaryFill
                borderColor: root.borderColor
                borderWidth: root.borderWidthPx
                stateLayerColor: root.primaryContent
                stateLayerOpacity: {
                    if (root.disabled) return 0.0
                    if (primaryMouse.pressed) return DaixToken.pressedOpacity
                    if (primaryMouse.isHovered) return DaixToken.hoverOpacity
                    return 0.0
                }
                topLeftRadius: root.isRtl ? root.innerGapRadius : primarySeg.outerR
                bottomLeftRadius: root.isRtl ? root.innerGapRadius : primarySeg.outerR
                topRightRadius: root.isRtl ? primarySeg.outerR : root.innerGapRadius
                bottomRightRadius: root.isRtl ? primarySeg.outerR : root.innerGapRadius
            }

            Row {
                id: primaryContentRow
                anchors.centerIn: parent
                width: Math.max(0, primarySeg.width - DaixToken.dp(24))
                spacing: DaixToken.dp(8)
                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

                DaixIcon {
                    id: primaryLeadingIcon
                    visible: root.leadingIcon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    size: DaixToken.dp(20)
                    source: root._isIconUrl(root.leadingIcon) ? root.leadingIcon : ""
                    glyph: root._isIconUrl(root.leadingIcon) ? "" : root.leadingIcon
                    color: root.primaryContent
                    reduceMotion: root.reduceMotion
                }

                Text {
                    id: primaryLabelText
                    visible: root.text !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(
                        implicitWidth,
                        Math.max(
                            0,
                            primaryContentRow.width
                                - (primaryLeadingIcon.visible ? (primaryLeadingIcon.width + primaryContentRow.spacing) : 0)
                        )
                    )
                    text: root.text
                    color: root.primaryContent
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
                    maximumLineCount: 1
                    elide: Text.ElideRight
}
}
MouseArea {
id: primaryMouse
anchors.fill: parent
enabled: !root.disabled
hoverEnabled: true
property bool isHovered: false
onEntered: isHovered = true
onExited: isHovered = false
onCanceled: isHovered = false
onClicked: {
isHovered = false
if (!root.disabled) root.clicked()
}
}
}
// Сегмент стрелки меню (морфится в полный круг при открытии меню)
Item {
id: menuSeg
width: root.menuButtonWidth
height: root.visualHeight
readonly property real morphedInner: root.innerGapRadius + (root.outerRadius - root.innerGapRadius) * root.menuOpenT
readonly property real outerR: root.outerRadius + (root.pressOuterRadius - root.outerRadius) * root.menuPressT
DaixRectangle {
anchors.fill: parent
fillColor: root.menuFill
borderColor: root.borderColor
borderWidth: root.borderWidthPx
stateLayerColor: root.menuContent
stateLayerOpacity: {
if (root.disabled) return 0.0
if (menuBtnMouse.pressed) return DaixToken.pressedOpacity
if (menuBtnMouse.isHovered) return DaixToken.hoverOpacity
return 0.0
}
topLeftRadius: root.isRtl ? menuSeg.outerR : menuSeg.morphedInner
bottomLeftRadius: root.isRtl ? menuSeg.outerR : menuSeg.morphedInner
topRightRadius: root.isRtl ? menuSeg.morphedInner : menuSeg.outerR
bottomRightRadius: root.isRtl ? menuSeg.morphedInner : menuSeg.outerR
}
DaixIcon {
id: menuArrowIcon
anchors.centerIn: parent
size: root.arrowIconSize
source: root._isIconUrl(root.menuIcon) ? root.menuIcon : ""
glyph: root._isIconUrl(root.menuIcon) ? "" : root.menuIcon
color: root.menuContent
reduceMotion: root.reduceMotion
rotation: root.arrowAngle
}
MouseArea {
id: menuBtnMouse
anchors.fill: parent
enabled: !root.disabled
hoverEnabled: true
property bool isHovered: false
onEntered: isHovered = true
onExited: isHovered = false
onCanceled: isHovered = false
onClicked: {
isHovered = false
root.toggleMenu()
}
}
}
}
// Встроенное M3 Expressive меню для SplitButton
DaixMenu {
id: splitMenuPopup
variant: "expressive"
open: root.menuOpen && root.menuCount > 0 && !root.disabled
model: root.effectiveMenuModel
labelRole: root.labelRole
leadingIconRole: root.iconRole
disabledRole: root.disabledRole
reduceMotion: root.reduceMotion
z: 25
x: root.isRtl ? 0 : Math.max(0, splitRow.width - width)
y: splitRow.y + splitRow.height + DaixToken.dp(4)
onItemClicked: function(idx, itemData) {
root.menuItemTriggered(idx, itemData)
root.closeMenu()
}
onClosed: {
if (root.menuOpen) root.closeMenu()
}
}
}
