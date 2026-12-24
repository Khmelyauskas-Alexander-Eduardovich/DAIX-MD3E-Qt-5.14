//DaixSideSheet
import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    property string variant: "modal" // "modal" | "standard"
    property string side: "end"      // "end" | "start" | "right" | "left"
    property bool open: false
    property string title: ""
    property string subtitle: ""
    property string closeIcon: "✕"
    property string backIcon: "←"
    property bool showCloseButton: true
    property bool showBackButton: false
    property bool dismissOnScrimClick: true
    property bool reduceMotion: DaixMotion.reduceMotion

    property int preferredWidth: DaixToken.dp(320)
    property int minSheetWidth: DaixToken.dp(240)
    property int maxSheetWidth: DaixToken.dp(400)

    default property alias content: sheetContentSlot.data

    signal opened()
    signal closed()
    signal backClicked()

    readonly property bool isModal: root.variant === "modal"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property bool anchorRight: {
        if (root.side === "right") return true
        if (root.side === "left") return false
        if (root.side === "start") return root.isRtl
        return !root.isRtl
    }

    readonly property int effectiveParentW: {
        if (root.width > 0) return root.width
        var p = root.parent
        while (p) {
            if (p.width > 0) return p.width
            p = p.parent
        }
        return DaixToken.dp(480)
    }

    readonly property int clampedSheetWidth: {
        var ceiling = Math.min(root.maxSheetWidth, Math.max(root.minSheetWidth, root.effectiveParentW - DaixToken.dp(48)))
        return Math.max(root.minSheetWidth, Math.min(ceiling, root.preferredWidth))
    }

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
        if (!root.open) {
            root.closed()
        } else {
            root.opened()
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

    function openSheet() {
        if (root.open) return
        root.open = true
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

    readonly property int overshootSkirt: DaixToken.dp(24)
    readonly property real clampedOpenFactor: Math.max(0.0, Math.min(1.06, root.openFactor))
    readonly property real sheetTranslateX: {
        var dir = root.anchorRight ? 1.0 : -1.0
        return dir * (root.clampedSheetWidth + DaixToken.dp(12)) * (1.0 - clampedOpenFactor)
    }

    implicitWidth: root.isModal
        ? root.effectiveParentW
        : Math.max(0, root.clampedSheetWidth * Math.max(0.0, Math.min(1.0, root.openFactor)))
    implicitHeight: DaixToken.dp(480)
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

    function closeSheet() {
        if (!root.open) return
        root.open = false
    }

    // Затемняющий фон для модального режима (M3 scrim 0.32)
    Rectangle {
        id: modalScrim
        visible: root.isModal && (root.openFactor > 0.005 || root.open)
        anchors.fill: parent
        color: DaixTheme.scrim
        opacity: Math.max(0.0, Math.min(0.32, 0.32 * root.openFactor))

        MouseArea {
            anchors.fill: parent
            enabled: root.isModal && root.open && root.dismissOnScrimClick
            Keys.onEscapePressed: root.closeSheet()
            onClicked: root.closeSheet()
        }
    }

    // Контейнер боковой шторки на аппаратном DaixRectangle (Qt 5.12 safe!)
    Item {
        id: sheetSurface
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        x: root.anchorRight ? (parent.width - root.clampedSheetWidth) : 0
        width: root.clampedSheetWidth
        transform: Translate {
            x: root.sheetTranslateX
            y: 0
        }

        DaixRectangle {
            id: sheetBg
            x: root.anchorRight ? 0 : -root.overshootSkirt
            y: 0
            width: parent.width + root.overshootSkirt
            height: parent.height
            fillColor: DaixTheme.surfaceContainerLow
            borderWidth: root.isModal ? 0 : DaixToken.dp(1)
            borderColor: root.isModal ? "transparent" : DaixTheme.outlineVariant
            topLeftRadius: root.anchorRight ? DaixToken.radiusLg : 0
            bottomLeftRadius: root.anchorRight ? DaixToken.radiusLg : 0
            topRightRadius: root.anchorRight ? 0 : DaixToken.radiusLg
            bottomRightRadius: root.anchorRight ? 0 : DaixToken.radiusLg
        }

        Item {
            id: headerBlock
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.topMargin: DaixToken.dp(12)
            anchors.leftMargin: DaixToken.dp(12)
            anchors.rightMargin: DaixToken.dp(12)
            height: Math.max(DaixToken.dp(48), headerTitleCol.implicitHeight)

            readonly property int leftReserve: (!root.isRtl && root.showBackButton ? DaixToken.dp(48) : 0)
                + (root.isRtl && root.showCloseButton ? DaixToken.dp(48) : 0)
            readonly property int rightReserve: (!root.isRtl && root.showCloseButton ? DaixToken.dp(48) : 0)
                + (root.isRtl && root.showBackButton ? DaixToken.dp(48) : 0)

            Item {
                id: backBtnHost
                visible: root.showBackButton
                anchors.verticalCenter: parent.verticalCenter
                x: root.isRtl ? (parent.width - width) : 0
                width: DaixToken.dp(48)
                height: DaixToken.dp(48)

                Rectangle {
                    anchors.centerIn: parent
                    width: DaixToken.dp(40)
                    height: DaixToken.dp(40)
                    radius: DaixToken.radiusFull
                    color: DaixTheme.onSurfaceVariant
                    opacity: {
                        if (backBtnMouse.pressed) return DaixToken.pressedOpacity
                        if (backBtnMouse.isHovered) return DaixToken.hoverOpacity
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

                DaixIcon {
                    anchors.centerIn: parent
                    size: DaixToken.dp(24)
                    source: root._isIconUrl(root.backIcon) ? root.backIcon : ""
                    glyph: root._isIconUrl(root.backIcon) ? "" : root.backIcon
                    mirrorInRtl: true
                    color: DaixTheme.onSurfaceVariant
                    reduceMotion: root.reduceMotion
                }

                MouseArea {
                    id: backBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    Keys.onEscapePressed: root.closeSheet()
                    Keys.onReturnPressed: root.backClicked()
                    Keys.onSpacePressed: root.backClicked()
                    onClicked: {
                        isHovered = false
                        root.backClicked()
                    }
                }
            }

            Column {
                id: headerTitleCol
                anchors.verticalCenter: parent.verticalCenter
                x: headerBlock.leftReserve + DaixToken.dp(4)
                width: Math.max(0, parent.width - headerBlock.leftReserve - headerBlock.rightReserve - DaixToken.dp(8))
                spacing: DaixToken.dp(2)

                Text {
                    visible: root.title !== ""
                    width: parent.width
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.title
                    color: DaixTheme.onSurface
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.titleLarge.pixelSize
                    font.weight: DaixType.titleLarge.emphasizedWeight
                    font.letterSpacing: DaixType.titleLarge.emphasizedLetterSpacing
                    elide: Text.ElideRight
                }

                Text {
                    visible: root.subtitle !== ""
                    width: parent.width
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.subtitle
                    color: DaixTheme.onSurfaceVariant
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.bodyMedium.pixelSize
                    font.weight: DaixType.bodyMedium.fontWeight
                    font.letterSpacing: DaixType.bodyMedium.letterSpacing
                    elide: Text.ElideRight
                    }
                    }
                    Item {
                    id: closeBtnHost
                    visible: root.showCloseButton
                    anchors.verticalCenter: parent.verticalCenter
                    x: root.isRtl ? 0 : (parent.width - width)
                    width: DaixToken.dp(48)
                    height: DaixToken.dp(48)
                    Rectangle {
                    anchors.centerIn: parent
                    width: DaixToken.dp(40)
                    height: DaixToken.dp(40)
                    radius: DaixToken.radiusFull
                    color: DaixTheme.onSurfaceVariant
                    opacity: {
                    if (closeBtnMouse.pressed) return DaixToken.pressedOpacity
                    if (closeBtnMouse.isHovered) return DaixToken.hoverOpacity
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
                    DaixIcon {
                    anchors.centerIn: parent
                    size: DaixToken.dp(24)
                    source: root._isIconUrl(root.closeIcon) ? root.closeIcon : ""
                    glyph: root._isIconUrl(root.closeIcon) ? "" : root.closeIcon
                    color: DaixTheme.onSurfaceVariant
                    reduceMotion: root.reduceMotion
                    }
                    MouseArea {
                    id: closeBtnMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    Keys.onEscapePressed: root.closeSheet()
                    Keys.onReturnPressed: root.closeSheet()
                    Keys.onSpacePressed: root.closeSheet()
                    onClicked: {
                    isHovered = false
                    root.closeSheet()
                    }
                    }
                    }
                    }
                    Rectangle {
                    id: headerDivider
                    visible: headerBlock.visible
                    anchors.top: headerBlock.bottom
                    anchors.topMargin: DaixToken.dp(8)
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: DaixToken.dp(1)
                    color: DaixTheme.outlineVariant
                    }
                    Flickable {
                    id: sheetFlickable
                    anchors.top: headerDivider.visible ? headerDivider.bottom : parent.top
                    anchors.topMargin: DaixToken.dp(12)
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: DaixToken.dp(16)
                    anchors.rightMargin: DaixToken.dp(16)
                    anchors.bottomMargin: DaixToken.dp(16)
                    contentWidth: width
                    contentHeight: sheetContentSlot.implicitHeight
                    clip: true
                    Item {
                    id: sheetContentSlot
                    width: sheetFlickable.width
                    implicitHeight: childrenRect.height
                    }
                    }
                    }
                    }
