import QtQuick 2.12
import "../core"

Item {
    id: root

    property bool open: false
    property string text: ""
    property string actionText: ""
    property bool showCloseIcon: false
    property string closeIcon: "✕"
    property int durationMs: 4000
    property bool closeOnEscape: true
    property bool reduceMotion: DaixMotion.reduceMotion

    property int minSnackbarWidth: DaixToken.dp(280)
    property int maxSnackbarWidth: DaixToken.dp(560)

    signal actionClicked()
    signal dismissed()
    signal opened()
    signal closed()

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool hasAction: root.actionText !== ""
    readonly property bool isMultiLine: messageMeasure.lineCount > 1

    readonly property int computedWidth: {
        var avail = root.width > 0 ? (root.width - DaixToken.dp(16)) : DaixToken.dp(344)
        var ceiling = Math.min(root.maxSnackbarWidth, Math.max(DaixToken.dp(200), avail))
        var actionW = root.hasAction ? Math.max(DaixToken.dp(64), actionMeasure.implicitWidth + DaixToken.dp(20)) : 0
        var closeW = root.showCloseIcon ? DaixToken.dp(48) : 0
        var needed = DaixToken.dp(16) + messageMeasure.implicitWidth + DaixToken.dp(12) + actionW + closeW + DaixToken.dp(8)
        var floorW = Math.min(ceiling, Math.max(root.minSnackbarWidth, DaixToken.dp(240)))
        return Math.max(floorW, Math.min(ceiling, Math.round(needed)))
    }

    readonly property int computedHeight: root.isMultiLine ? DaixToken.dp(68) : DaixToken.dp(48)

    property real rawOpen: root.open ? 1.0 : 0.0
    property real fromOpen: rawOpen
    readonly property real springOpen: DaixMotion.springProgress(
        rawOpen,
        DaixMotion.active.spatialDefault
    )
    readonly property real openFactor: root.reduceMotion
        ? (root.open ? 1.0 : 0.0)
        : (fromOpen + ((root.open ? 1.0 : 0.0) - fromOpen) * springOpen)

    onOpenChanged: {
        if (root.open) {
            root.opened()
            if (root.durationMs > 0) {
                autoDismissTimer.interval = root.durationMs
                autoDismissTimer.restart()
            } else {
                autoDismissTimer.stop()
            }
        } else {
            autoDismissTimer.stop()
            root.closed()
        }
        if (root.reduceMotion) {
            fromOpen = root.open ? 1.0 : 0.0
            rawOpen = root.open ? 1.0 : 0.0
            return
        }
        fromOpen = openFactor
        openAnim.stop()
        rawOpen = 0.0
        openAnim.start()
    }

    NumberAnimation {
        id: openAnim
        target: root
        property: "rawOpen"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialDefault)
        easing.type: Easing.Linear
        onStopped: {
            root.fromOpen = root.open ? 1.0 : 0.0
        }
    }

    Timer {
        id: autoDismissTimer
        repeat: false
        onTriggered: root.dismissSnackbar()
    }

    readonly property real clampedOpen: Math.max(0.0, Math.min(1.06, root.openFactor))
    readonly property real slideOffsetY: DaixToken.dp(24) * (1.0 - clampedOpen)
    readonly property real barScale: 0.94 + 0.06 * clampedOpen
    readonly property real barOpacity: Math.max(0.0, Math.min(1.0, root.openFactor))

    implicitWidth: DaixToken.dp(360)
    implicitHeight: DaixToken.dp(68)
    visible: openFactor > 0.005 || root.open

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

    function triggerAction() {
        autoDismissTimer.stop()
        root.actionClicked()
        root.open = false
    }

    function dismissSnackbar() {
        autoDismissTimer.stop()
        root.dismissed()
        root.open = false
    }

    Text {
        id: actionMeasure
        visible: false
        text: root.actionText
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.labelLarge.pixelSize
        font.weight: DaixType.labelLarge.emphasizedWeight
        font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
    }

    Text {
        id: messageMeasure
        visible: false
        width: {
            var maxW = root.maxSnackbarWidth > 0 ? root.maxSnackbarWidth : DaixToken.dp(560)
            var actionW = root.hasAction ? Math.max(DaixToken.dp(64), actionMeasure.implicitWidth + DaixToken.dp(20)) : 0
            var closeW = root.showCloseIcon ? DaixToken.dp(48) : 0
            return Math.max(DaixToken.dp(80), maxW - DaixToken.dp(28) - actionW - closeW)
        }
        text: root.text
        wrapMode: Text.WordWrap
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.bodyMedium.pixelSize
        font.weight: DaixType.bodyMedium.fontWeight
        font.letterSpacing: DaixType.bodyMedium.letterSpacing
    }

    // Мягкая 3-слойная elevation-тень Snackbar
    Repeater {
        model: root.barOpacity > 0.01 ? 3 : 0
        Rectangle {
            readonly property real spread: DaixToken.dp((index + 1) * 1.4)
            readonly property real yOffset: DaixToken.dp((index + 1) * 1.2)
            x: (root.width - snackCard.width - spread) * 0.5
            y: (root.height - snackCard.height) + yOffset
            width: snackCard.width + spread
            height: snackCard.height + spread * 0.4
            radius: DaixToken.radiusXs + spread * 0.5
            color: DaixTheme.shadow
            opacity: ((DaixTheme.darkMode ? 0.16 : 0.08) * root.barOpacity) / (index + 1)
            transform: [
                Scale {
                    origin.x: width * 0.5
                    origin.y: height * 0.5
                    xScale: root.barScale
                    yScale: root.barScale
                },
                Translate { x: 0; y: root.slideOffsetY }
            ]
        }
    }

    Rectangle {
        id: snackCard
        x: (parent.width - width) * 0.5
        y: parent.height - height
        width: root.computedWidth
        height: root.computedHeight
        radius: DaixToken.radiusXs
        color: DaixTheme.inverseSurface
        opacity: root.barOpacity
        transform: [
            Scale {
                origin.x: snackCard.width * 0.5
                origin.y: snackCard.height * 0.5
                xScale: root.barScale
                yScale: root.barScale
            },
            Translate { x: 0; y: root.slideOffsetY }
        ]

        Row {
            anchors.fill: parent
            anchors.leftMargin: DaixToken.dp(16)
            anchors.rightMargin: root.showCloseIcon ? DaixToken.dp(4) : DaixToken.dp(8)
            spacing: DaixToken.dp(8)
            layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

            readonly property int rightControlsWidth: {
                var w = 0
                if (root.hasAction) w += actionBtn.width + DaixToken.dp(8)
                if (root.showCloseIcon) w += closeBtn.width
                return w
            }

            Text {
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, parent.width - parent.rightControlsWidth - DaixToken.dp(8))
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                verticalAlignment: Text.AlignVCenter
                text: root.text
                color: DaixTheme.inverseOnSurface
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodyMedium.pixelSize
                font.weight: DaixType.bodyMedium.fontWeight
                font.letterSpacing: DaixType.bodyMedium.letterSpacing
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            Item {
                id: actionBtn
                visible: root.hasAction
                anchors.verticalCenter: parent.verticalCenter
                height: Math.max(DaixToken.dp(48), parent.height)
                width: Math.max(DaixToken.dp(64), actionTextItem.implicitWidth + DaixToken.dp(20))

                Rectangle {
                    anchors.centerIn: parent
                    width: parent.width
                    height: DaixToken.dp(36)
                    radius: DaixToken.radiusFull
                    color: DaixTheme.inversePrimary
                    opacity: {
                        if (actionMouse.pressed) return DaixToken.pressedOpacity
                        if (actionMouse.isHovered) return DaixToken.hoverOpacity
                        return 0.0
                    }
                }

                Text {
                    id: actionTextItem
                    anchors.centerIn: parent
                    text: root.actionText
                    color: DaixTheme.inversePrimary
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
                }

                MouseArea {
                    id: actionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                        isHovered = false
root.triggerAction()
}
}
}
Item {
id: closeBtn
visible: root.showCloseIcon
anchors.verticalCenter: parent.verticalCenter
width: DaixToken.dp(48)
height: Math.max(DaixToken.dp(48), parent.height)
Rectangle {
anchors.centerIn: parent
width: DaixToken.dp(40)
height: DaixToken.dp(40)
radius: DaixToken.radiusFull
color: DaixTheme.inverseOnSurface
opacity: {
if (closeMouse.pressed) return DaixToken.pressedOpacity
if (closeMouse.isHovered) return DaixToken.hoverOpacity
return 0.0
}
}
DaixIcon {
anchors.centerIn: parent
size: DaixToken.dp(20)
source: root._isIconUrl(root.closeIcon) ? root.closeIcon : ""
glyph: root._isIconUrl(root.closeIcon) ? "" : root.closeIcon
color: DaixTheme.inverseOnSurface
reduceMotion: root.reduceMotion
}
MouseArea {
id: closeMouse
anchors.fill: parent
hoverEnabled: true
property bool isHovered: false
onEntered: isHovered = true
onExited: isHovered = false
onCanceled: isHovered = false
onClicked: {
isHovered = false
root.dismissSnackbar()
}
}
}
}
}
}
