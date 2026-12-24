import QtQuick 2.12
import "../core"

Item {
    id: root

    // Вариант ("plain" | "rich"), состояние, расположение и тексты M3
    property string variant: "plain"
    property bool open: false
    property string placement: "above"
    property string title: ""
    property string text: ""
    property string confirmText: ""
    property string dismissText: ""
    property bool disabled: false
    property bool closeOnEscape: true
    property bool reduceMotion: DaixMotion.reduceMotion

    // Привязка к целевому элементу или координатам (в координатах родителя root)
    property Item targetItem: null
    property real anchorX: root.width * 0.5
    property real anchorY: root.height * 0.5
    property int targetWidth: 0
    property int targetHeight: 0
    property int gap: DaixToken.dp(4)

    // Ограничения ширины по спеке M3
    property int plainMaxWidth: DaixToken.dp(200)
    property int richMinWidth: DaixToken.dp(220)
    property int richMaxWidth: DaixToken.dp(320)

    // Слот дополнительного содержимого для rich tooltip
    default property alias content: richContentSlot.data

    signal confirmed()
    signal dismissed()
    signal opened()
    signal closed()

    readonly property bool isRich: root.variant === "rich"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool hasTitle: root.isRich && root.title !== ""
    readonly property bool hasText: root.text !== ""
    readonly property bool hasCustomContent: root.isRich && richContentSlot.implicitHeight > 0
    readonly property bool hasConfirm: root.isRich && root.confirmText !== ""
    readonly property bool hasDismiss: root.isRich && root.dismissText !== ""
    readonly property bool hasActions: root.hasConfirm || root.hasDismiss

    readonly property real refCenterX: {
        if (root.targetItem && root.targetItem.parent) {
            var p = root.targetItem.parent.mapToItem(root, root.targetItem.x + root.targetItem.width * 0.5, root.targetItem.y + root.targetItem.height * 0.5)
            return p.x
        }
        return root.anchorX + root.targetWidth * 0.5
    }

    readonly property real refTopY: {
        if (root.targetItem && root.targetItem.parent) {
            var pTop = root.targetItem.parent.mapToItem(root, root.targetItem.x, root.targetItem.y)
            return pTop.y
        }
        return root.anchorY
    }

    readonly property real refBottomY: {
        if (root.targetItem && root.targetItem.parent) {
            var pBot = root.targetItem.parent.mapToItem(root, root.targetItem.x, root.targetItem.y + root.targetItem.height)
            return pBot.y
        }
        return root.anchorY + root.targetHeight
    }

    readonly property int computedWidth: {
        var parentW = root.width > 0 ? root.width : DaixToken.dp(360)
        if (!root.isRich) {
            var rawPlainW = plainMeasure.implicitWidth + DaixToken.dp(16)
            return Math.max(DaixToken.dp(24), Math.min(root.plainMaxWidth, Math.min(parentW - DaixToken.dp(16), Math.round(rawPlainW))))
        }
        var maxAllowed = Math.min(root.richMaxWidth, Math.max(DaixToken.dp(160), parentW - DaixToken.dp(16)))
        var minAllowed = Math.min(maxAllowed, root.richMinWidth)
        var textW = Math.max(
            richTitleMeasure.implicitWidth,
            richBodyMeasure.implicitWidth,
            richContentSlot.implicitHeight > 0 ? minAllowed : 0
        ) + DaixToken.dp(32)
        return Math.max(minAllowed, Math.min(maxAllowed, Math.round(textW)))
    }

    readonly property int computedHeight: {
        if (!root.isRich) {
            var hPlain = plainMeasure.implicitHeight + DaixToken.dp(8)
            return Math.max(DaixToken.dp(24), Math.round(hPlain))
        }
        var hRich = DaixToken.dp(24)
        if (hasTitle) hRich += richTitleMeasure.implicitHeight + DaixToken.dp(4)
        if (hasText) hRich += richBodyMeasure.implicitHeight + DaixToken.dp(8)
        if (hasCustomContent) hRich += richContentSlot.implicitHeight + DaixToken.dp(8)
        if (hasActions) hRich += DaixToken.dp(48)
        return Math.max(DaixToken.dp(40), Math.round(hRich))
    }

    readonly property real clampedX: {
        var w = root.computedWidth
        var idealX = root.refCenterX - w * 0.5
        if (root.width <= 0) return idealX
        var margin = DaixToken.dp(8)
        return Math.max(margin, Math.min(root.width - w - margin, idealX))
    }

    readonly property real clampedY: {
        var h = root.computedHeight
        var aboveY = root.refTopY - h - root.gap
        var belowY = root.refBottomY + root.gap
        if (root.height <= 0) {
            return root.placement === "below" ? belowY : aboveY
        }
        var margin = DaixToken.dp(8)
        if (root.placement === "below") {
            if (belowY + h + margin <= root.height) return belowY
            if (aboveY >= margin) return aboveY
            return Math.max(margin, Math.min(root.height - h - margin, belowY))
        } else {
            if (aboveY >= margin) return aboveY
            if (belowY + h + margin <= root.height) return belowY
            return Math.max(margin, Math.min(root.height - h - margin, aboveY))
        }
    }

    property real openProgress: root.open ? 1.0 : 0.0

    onOpenChanged: {
        if (root.open) {
            root.opened()
        } else {
            root.closed()
        }
        openAnim.stop()
        if (root.reduceMotion) {
            openProgress = root.open ? 1.0 : 0.0
            return
        }
        openAnim.to = root.open ? 1.0 : 0.0
        openAnim.start()
    }

    NumberAnimation {
        id: openAnim
        target: root
        property: "openProgress"
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: DaixMotion.active.spatialFast.easingType
    }

    readonly property real clampedOpen: Math.max(0.0, Math.min(1.0, root.openProgress))
    readonly property real tipScale: 0.9 + 0.1 * clampedOpen
    readonly property real tipOpacity: (root.disabled ? DaixToken.disabledContentOpacity : 1.0) * clampedOpen

    implicitWidth: DaixToken.dp(200)
    implicitHeight: DaixToken.dp(80)
    visible: openProgress > 0.005 || root.open

    function acceptTooltip() {
        root.confirmed()
        root.open = false
    }

    function dismissTooltip() {
        root.dismissed()
        root.open = false
    }

    Text {
        id: plainMeasure
        visible: false
        width: Math.max(DaixToken.dp(16), root.plainMaxWidth - DaixToken.dp(16))
        text: root.text
        wrapMode: Text.WordWrap
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.bodySmall.pixelSize
        font.weight: DaixType.bodySmall.fontWeight
        font.letterSpacing: DaixType.bodySmall.letterSpacing
    }

    Text {
        id: richTitleMeasure
        visible: false
        width: Math.max(DaixToken.dp(120), root.richMaxWidth - DaixToken.dp(32))
        text: root.title
        wrapMode: Text.WordWrap
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.titleSmall.pixelSize
        font.weight: DaixType.titleSmall.emphasizedWeight
        font.letterSpacing: DaixType.titleSmall.emphasizedLetterSpacing
    }

    Text {
        id: richBodyMeasure
        visible: false
        width: Math.max(DaixToken.dp(120), root.richMaxWidth - DaixToken.dp(32))
        text: root.text
        wrapMode: Text.WordWrap
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.bodyMedium.pixelSize
        font.weight: DaixType.bodyMedium.fontWeight
        font.letterSpacing: DaixType.bodyMedium.letterSpacing
    }

    // Мягкая 3-слойная elevation-тень для rich tooltip
    Repeater {
        model: (root.isRich && root.tipOpacity > 0.01) ? 3 : 0
        Rectangle {
            readonly property real spread: DaixToken.dp((index + 1) * 1.4)
            readonly property real yOffset: DaixToken.dp((index + 1) * 1.1)
            x: root.clampedX - spread * 0.5
            y: root.clampedY + yOffset
            width: root.computedWidth + spread
            height: root.computedHeight + spread * 0.4
            radius: DaixToken.radiusMd + spread * 0.5
            color: DaixTheme.shadow
            opacity: ((DaixTheme.darkMode ? 0.14 : 0.08) * root.tipOpacity) / (index + 1)
            transform: Scale {
                origin.x: width * 0.5
                origin.y: height * 0.5
                xScale: root.tipScale
                yScale: root.tipScale
            }
        }
    }

    // Контейнер тултипа (plain: inverseSurface / 4 dp; rich: surfaceContainer / 12 dp)
    Rectangle {
        id: tooltipBox
        x: root.clampedX
        y: root.clampedY
        width: root.computedWidth
        height: root.computedHeight
        radius: root.isRich ? DaixToken.radiusMd : DaixToken.radiusXs
        color: root.isRich ? DaixTheme.surfaceContainer : DaixTheme.inverseSurface
        border.width: root.isRich ? DaixToken.dp(1) : 0
        border.color: root.isRich ? DaixTheme.outlineVariant : "transparent"
        opacity: root.tipOpacity
        transform: Scale {
            origin.x: tooltipBox.width * 0.5
            origin.y: tooltipBox.height * 0.5
            xScale: root.tipScale
            yScale: root.tipScale
        }

        // Plain tooltip текст
        Text {
            visible: !root.isRich && root.hasText
            anchors.centerIn: parent
            width: Math.max(0, parent.width - DaixToken.dp(16))
            horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
            verticalAlignment: Text.AlignVCenter
            text: root.text
            color: DaixTheme.inverseOnSurface
            font.family: DaixType.bodyFamily
font.pixelSize: DaixType.bodySmall.pixelSize
font.weight: DaixType.bodySmall.fontWeight
font.letterSpacing: DaixType.bodySmall.letterSpacing
wrapMode: Text.WordWrap
}
// Rich tooltip содержимое
Column {
visible: root.isRich
anchors.fill: parent
anchors.leftMargin: DaixToken.dp(16)
anchors.rightMargin: DaixToken.dp(16)
anchors.topMargin: DaixToken.dp(12)
anchors.bottomMargin: DaixToken.dp(12)
spacing: DaixToken.dp(6)
Text {
visible: root.hasTitle
width: parent.width
horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
text: root.title
color: DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.titleSmall.pixelSize
font.weight: DaixType.titleSmall.emphasizedWeight
font.letterSpacing: DaixType.titleSmall.emphasizedLetterSpacing
wrapMode: Text.WordWrap
}
Text {
visible: root.hasText
width: parent.width
horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
text: root.text
color: DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.bodyMedium.pixelSize
font.weight: DaixType.bodyMedium.fontWeight
font.letterSpacing: DaixType.bodyMedium.letterSpacing
wrapMode: Text.WordWrap
}
Item {
id: richContentSlot
width: parent.width
implicitHeight: childrenRect.height
}
// Кнопки действий rich tooltip (>= 48 dp touch target)
Row {
visible: root.hasActions
width: parent.width
height: DaixToken.dp(48)
spacing: DaixToken.dp(8)
layoutDirection: root.isRtl ? Qt.LeftToRight : Qt.RightToLeft
Item {
id: tipConfirmBtn
visible: root.hasConfirm
height: DaixToken.dp(48)
width: Math.max(DaixToken.dp(56), tipConfirmText.implicitWidth + DaixToken.dp(16))
Rectangle {
anchors.fill: parent
anchors.topMargin: DaixToken.dp(4)
anchors.bottomMargin: DaixToken.dp(4)
radius: DaixToken.radiusFull
color: DaixTheme.primary
opacity: {
if (tipConfirmMouse.pressed) return DaixToken.pressedOpacity
if (tipConfirmMouse.isHovered) return DaixToken.hoverOpacity
return 0.0
}
}
Text {
id: tipConfirmText
anchors.centerIn: parent
text: root.confirmText
color: DaixTheme.primary
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.labelLarge.pixelSize
font.weight: DaixType.labelLarge.emphasizedWeight
font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
}
MouseArea {
id: tipConfirmMouse
anchors.fill: parent
hoverEnabled: true
property bool isHovered: false
onEntered: isHovered = true
onExited: isHovered = false
onCanceled: isHovered = false
Keys.onPressed: {
if (event.key === Qt.Key_Escape && root.closeOnEscape) {
root.dismissTooltip()
event.accepted = true
} else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
root.acceptTooltip()
event.accepted = true
}
}
onClicked: {
isHovered = false
root.acceptTooltip()
}
}
}
Item {
id: tipDismissBtn
visible: root.hasDismiss
height: DaixToken.dp(48)
width: Math.max(DaixToken.dp(56), tipDismissText.implicitWidth + DaixToken.dp(16))
Rectangle {
anchors.fill: parent
anchors.topMargin: DaixToken.dp(4)
anchors.bottomMargin: DaixToken.dp(4)
radius: DaixToken.radiusFull
color: DaixTheme.primary
opacity: {
if (tipDismissMouse.pressed) return DaixToken.pressedOpacity
if (tipDismissMouse.isHovered) return DaixToken.hoverOpacity
return 0.0
}
}
Text {
id: tipDismissText
anchors.centerIn: parent
text: root.dismissText
color: DaixTheme.primary
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.labelLarge.pixelSize
font.weight: DaixType.labelLarge.emphasizedWeight
font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
}
MouseArea {
id: tipDismissMouse
anchors.fill: parent
hoverEnabled: true
property bool isHovered: false
onEntered: isHovered = true
onExited: isHovered = false
onCanceled: isHovered = false
Keys.onPressed: {
if (event.key === Qt.Key_Escape && root.closeOnEscape) {
root.dismissTooltip()
event.accepted = true
} else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
root.dismissTooltip()
event.accepted = true
}
}
onClicked: {
isHovered = false
root.dismissTooltip()
}
}
}
}
}
}
}
