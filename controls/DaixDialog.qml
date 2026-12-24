import QtQuick 2.12
import "../core"

Item {
    id: root

    property string variant: "basic" // "basic" | "fullscreen"
    property bool open: false
    property string icon: ""
    property string title: ""
    property string text: ""
    property string confirmText: ""
    property string dismissText: ""
    property string closeIcon: "✕"
    property bool destructiveConfirm: false
    property bool dismissOnScrimClick: true
    property bool closeOnEscape: true
    property bool reduceMotion: DaixMotion.reduceMotion

    property int minDialogWidth: DaixToken.dp(280)
    property int maxDialogWidth: DaixToken.dp(560)
    property int maxDialogHeight: DaixToken.dp(540)

    default property alias content: dialogContentSlot.data

    signal confirmed()
    signal dismissed()
    signal opened()
    signal closed()

    readonly property bool isFullscreen: root.variant === "fullscreen"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool hasIcon: !root.isFullscreen && root.icon !== ""
    readonly property bool hasTitle: root.title !== ""
    readonly property bool hasText: root.text !== ""
    readonly property bool hasCustomContent: dialogContentSlot.implicitHeight > 0
    readonly property bool hasConfirm: root.confirmText !== ""
    readonly property bool hasDismiss: root.dismissText !== ""
    readonly property bool hasActions: !root.isFullscreen && (root.hasConfirm || root.hasDismiss)

    readonly property int computedWidth: {
        if (root.isFullscreen) {
            return root.width > 0 ? root.width : DaixToken.dp(360)
        }
        var avail = root.width > 0 ? (root.width - DaixToken.dp(48)) : DaixToken.dp(312)
        var ceiling = Math.min(root.maxDialogWidth, Math.max(root.minDialogWidth, avail))
        return Math.max(DaixToken.dp(240), Math.min(ceiling, Math.max(root.minDialogWidth, DaixToken.dp(320))))
    }

    readonly property int computedHeight: {
        if (root.isFullscreen) {
            return root.height > 0 ? root.height : DaixToken.dp(640)
        }
        var innerH = DaixToken.dp(48)
        if (hasIcon) innerH += DaixToken.dp(40)
        if (hasTitle) innerH += titleMeasure.implicitHeight + DaixToken.dp(16)
        if (hasText || hasCustomContent) {
            var bodyH = (hasText ? bodyMeasure.implicitHeight : 0)
                + ((hasText && hasCustomContent) ? DaixToken.dp(12) : 0)
                + (hasCustomContent ? dialogContentSlot.implicitHeight : 0)
            innerH += bodyH + DaixToken.dp(24)
        }
        if (hasActions) innerH += DaixToken.dp(48)
        var ceilingH = root.height > 0
            ? Math.min(root.maxDialogHeight, Math.max(DaixToken.dp(140), root.height - DaixToken.dp(48)))
            : root.maxDialogHeight
        return Math.max(DaixToken.dp(136), Math.min(ceilingH, innerH))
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
        if (root.open) {
            root.opened()
        } else {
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

    readonly property real clampedOpen: Math.max(0.0, Math.min(1.06, root.openFactor))
    readonly property real dialogScale: root.isFullscreen
        ? (0.96 + 0.04 * clampedOpen)
        : (0.88 + 0.12 * clampedOpen)
    readonly property real fullscreenOffsetY: root.isFullscreen
        ? (DaixToken.dp(48) * (1.0 - clampedOpen))
        : 0.0
    readonly property real dialogOpacity: Math.max(0.0, Math.min(1.0, root.openFactor))

    implicitWidth: DaixToken.dp(360)
    implicitHeight: DaixToken.dp(320)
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

    function acceptDialog() {
        root.confirmed()
        root.open = false
    }

    function cancelDialog() {
        root.dismissed()
        root.open = false
    }

    Text {
        id: titleMeasure
        visible: false
        width: Math.max(DaixToken.dp(120), root.computedWidth - DaixToken.dp(48))
        text: root.title
        wrapMode: Text.WordWrap
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.headlineSmall.pixelSize
        font.weight: DaixType.headlineSmall.fontWeight
        font.letterSpacing: DaixType.headlineSmall.letterSpacing
    }

    Text {
        id: bodyMeasure
        visible: false
        width: Math.max(DaixToken.dp(120), root.computedWidth - DaixToken.dp(48))
        text: root.text
        wrapMode: Text.WordWrap
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.bodyMedium.pixelSize
        font.weight: DaixType.bodyMedium.fontWeight
        font.letterSpacing: DaixType.bodyMedium.letterSpacing
    }

    // Затемняющий фон M3 (scrim 0.32)
    Rectangle {
        id: scrimLayer
        visible: !root.isFullscreen
        anchors.fill: parent
        color: DaixTheme.scrim
        opacity: Math.max(0.0, Math.min(0.32, 0.32 * root.dialogOpacity))

        MouseArea {
            anchors.fill: parent
            enabled: root.open && root.dismissOnScrimClick
            Keys.onEscapePressed: {
                if (root.closeOnEscape) root.cancelDialog()
            }
            onClicked: root.cancelDialog()
        }
    }

    // Мягкая 3-слойная elevation-тень диалога
    Repeater {
        model: (!root.isFullscreen && root.dialogOpacity > 0.01) ? 3 : 0
        Rectangle {
            readonly property real spread: DaixToken.dp((index + 1) * 1.8)
            readonly property real yOffset: DaixToken.dp((index + 1) * 1.5)
            x: (root.width - dialogCard.width - spread) * 0.5
            y: (root.height - dialogCard.height) * 0.5 + yOffset
            width: dialogCard.width + spread
            height: dialogCard.height + spread * 0.4
            radius: DaixToken.radiusXl + spread * 0.5
            color: DaixTheme.shadow
            opacity: ((DaixTheme.darkMode ? 0.16 : 0.09) * root.dialogOpacity) / (index + 1)
            transform: Scale {
                origin.x: width * 0.5
                origin.y: height * 0.5
                xScale: root.dialogScale
                yScale: root.dialogScale
            }
        }
    }

    Rectangle {
        id: dialogCard
        x: root.isFullscreen ? 0 : (parent.width - width) * 0.5
        y: root.isFullscreen ? 0 : (parent.height - height) * 0.5
        width: root.computedWidth
        height: root.computedHeight
        radius: root.isFullscreen ? 0 : DaixToken.radiusXl
        color: root.isFullscreen ? DaixTheme.surface : DaixTheme.surfaceContainerHigh
        opacity: root.dialogOpacity
        transform: [
            Scale {
                origin.x: dialogCard.width * 0.5
                origin.y: dialogCard.height * 0.5
                xScale: root.dialogScale
                yScale: root.dialogScale
            },
            Translate {
                x: 0
                y: root.fullscreenOffsetY
            }
        ]

        Item {
            id: fullscreenHeader
            visible: root.isFullscreen
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: DaixToken.dp(56)

            Item {
                id: fsCloseBtn
                anchors.verticalCenter: parent.verticalCenter
                x: root.isRtl ? (parent.width - width - DaixToken.dp(4)) : DaixToken.dp(4)
                width: DaixToken.dp(48)
                height: DaixToken.dp(48)

                Rectangle {
                    anchors.centerIn: parent
                    width: DaixToken.dp(40)
                    height: DaixToken.dp(40)
                    radius: DaixToken.radiusFull
                    color: DaixTheme.onSurfaceVariant
                    opacity: {
                        if (fsCloseMouse.pressed) return DaixToken.pressedOpacity
                        if (fsCloseMouse.isHovered) return DaixToken.hoverOpacity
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
                    color: DaixTheme.onSurface
                    reduceMotion: root.reduceMotion
                    }
                    MouseArea {
                    id: fsCloseMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                    isHovered = false
                    root.cancelDialog()
                    }
                    }
                    }
                    Text {
                    visible: root.hasTitle
                    anchors.verticalCenter: parent.verticalCenter
                    x: root.isRtl
                    ? (fsActionBtn.visible ? (fsActionBtn.width + DaixToken.dp(12)) : DaixToken.dp(16))
                    : (fsCloseBtn.x + fsCloseBtn.width + DaixToken.dp(8))
                    width: Math.max(
                    0,
                    parent.width
                    - fsCloseBtn.width
                    - (fsActionBtn.visible ? (fsActionBtn.width + DaixToken.dp(16)) : DaixToken.dp(20))
                    )
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.title
                    color: DaixTheme.onSurface
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.titleLarge.pixelSize
                    font.weight: DaixType.titleLarge.fontWeight
                    font.letterSpacing: DaixType.titleLarge.letterSpacing
                    elide: Text.ElideRight
                    }
                    Item {
                    id: fsActionBtn
                    visible: root.hasConfirm
                    anchors.verticalCenter: parent.verticalCenter
                    x: root.isRtl ? DaixToken.dp(8) : (parent.width - width - DaixToken.dp(8))
                    height: DaixToken.dp(48)
                    width: Math.max(DaixToken.dp(64), fsActionText.implicitWidth + DaixToken.dp(24))
                    readonly property color fsActionColor: root.destructiveConfirm
                    ? DaixTheme.error
                    : DaixTheme.primary
                    Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: DaixToken.dp(4)
                    anchors.bottomMargin: DaixToken.dp(4)
                    radius: DaixToken.radiusFull
                    color: fsActionBtn.fsActionColor
                    opacity: {
                    if (fsActionMouse.pressed) return DaixToken.pressedOpacity
                    if (fsActionMouse.isHovered) return DaixToken.hoverOpacity
                    return 0.0
                    }
                    }
                    Text {
                    id: fsActionText
                    anchors.centerIn: parent
                    text: root.confirmText
                    color: fsActionBtn.fsActionColor
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
                    }
                    MouseArea {
                    id: fsActionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                    isHovered = false
                    root.acceptDialog()
                    }
                    }
                    }
                    }
                    Rectangle {
                    id: fullscreenDivider
                    visible: root.isFullscreen
                    anchors.top: fullscreenHeader.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: DaixToken.dp(1)
                    color: DaixTheme.outlineVariant
                    }
                    Column {
                    id: mainDialogColumn
                    visible: !root.isFullscreen
                    anchors.fill: parent
                    anchors.margins: DaixToken.dp(24)
                    spacing: 0
                    Item {
                    visible: root.hasIcon
                    width: parent.width
                    height: DaixToken.dp(40)
                    DaixIcon {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    size: DaixToken.dp(24)
                    source: root._isIconUrl(root.icon) ? root.icon : ""
                    glyph: root._isIconUrl(root.icon) ? "" : root.icon
                    color: root.destructiveConfirm ? DaixTheme.error : DaixTheme.primary
                    reduceMotion: root.reduceMotion
                    }
                    }
                    Text {
                    id: dialogTitleText
                    visible: root.hasTitle
                    width: parent.width
                    horizontalAlignment: root.hasIcon
                    ? Text.AlignHCenter
                    : (root.isRtl ? Text.AlignRight : Text.AlignLeft)
                    text: root.title
                    color: DaixTheme.onSurface
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.headlineSmall.pixelSize
                    font.weight: DaixType.headlineSmall.fontWeight
                    font.letterSpacing: DaixType.headlineSmall.letterSpacing
                    wrapMode: Text.WordWrap
                    }
                    Item {
                    visible: root.hasTitle && (root.hasText || root.hasCustomContent)
                    width: 1
                    height: DaixToken.dp(16)
                    }
                    Flickable {
                    id: bodyFlick
                    visible: root.hasText || root.hasCustomContent
                    width: parent.width
                    height: Math.max(
                    0,
                    parent.height
                    - (root.hasIcon ? DaixToken.dp(40) : 0)
                    - (root.hasTitle ? (dialogTitleText.implicitHeight + DaixToken.dp(16)) : 0)
                    - (root.hasActions ? (DaixToken.dp(48) + DaixToken.dp(24)) : 0)
                    )
                    contentWidth: width
                    contentHeight: bodyInnerCol.implicitHeight
                    clip: true
                    Column {
                    id: bodyInnerCol
                    width: bodyFlick.width
                    spacing: DaixToken.dp(12)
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
                    id: basicContentHost
                    width: parent.width
                    implicitHeight: dialogContentSlot.implicitHeight
                    }
                    }
                    }
                    Item {
                    visible: root.hasActions
                    width: 1
                    height: DaixToken.dp(24)
                    }
                    Row {
                    id: actionsRow
                    visible: root.hasActions
                    width: parent.width
                    height: DaixToken.dp(48)
                    spacing: DaixToken.dp(8)
                    layoutDirection: root.isRtl ? Qt.LeftToRight : Qt.RightToLeft
                    Item {
                    id: confirmBtn
                    visible: root.hasConfirm
                    height: DaixToken.dp(48)
                    width: Math.max(DaixToken.dp(64), confirmTextItem.implicitWidth + DaixToken.dp(24))
                    readonly property color actionColor: root.destructiveConfirm
                    ? DaixTheme.error
                    : DaixTheme.primary
                    Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: DaixToken.dp(4)
                    anchors.bottomMargin: DaixToken.dp(4)
                    radius: DaixToken.radiusFull
                    color: confirmBtn.actionColor
                    opacity: {
                    if (confirmMouse.pressed) return DaixToken.pressedOpacity
                    if (confirmMouse.isHovered) return DaixToken.hoverOpacity
                    return 0.0
                    }
                    }
                    Text {
                    id: confirmTextItem
                    anchors.centerIn: parent
                    text: root.confirmText
                    color: confirmBtn.actionColor
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
                    }
                    MouseArea {
                    id: confirmMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                    isHovered = false
                    root.acceptDialog()
                    }
                    }
                    }
                    Item {
                    id: dismissBtn
                    visible: root.hasDismiss
                    height: DaixToken.dp(48)
                    width: Math.max(DaixToken.dp(64), dismissTextItem.implicitWidth + DaixToken.dp(24))
                    Rectangle {
                    anchors.fill: parent
                    anchors.topMargin: DaixToken.dp(4)
                    anchors.bottomMargin: DaixToken.dp(4)
                    radius: DaixToken.radiusFull
                    color: DaixTheme.primary
                    opacity: {
                    if (dismissMouse.pressed) return DaixToken.pressedOpacity
                    if (dismissMouse.isHovered) return DaixToken.hoverOpacity
                    return 0.0
                    }
                    }
                    Text {
                    id: dismissTextItem
                    anchors.centerIn: parent
                    text: root.dismissText
                    color: DaixTheme.primary
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    font.letterSpacing: DaixType.labelLarge.emphasizedLetterSpacing
                    }
                    MouseArea {
                    id: dismissMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                    isHovered = false
                    root.cancelDialog()
                    }
                    }
                    }
                    }
                    }
                    Flickable {
                    id: fullscreenFlick
                    visible: root.isFullscreen
                    anchors.top: fullscreenDivider.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: DaixToken.dp(16)
                    contentWidth: width
                    contentHeight: fullscreenCol.implicitHeight
                    clip: true
                    Column {
                    id: fullscreenCol
                    width: fullscreenFlick.width
                    spacing: DaixToken.dp(12)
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
                    id: fsContentHost
                    width: parent.width
                    implicitHeight: dialogContentSlot.implicitHeight
                    }
                    }
                    }
                    Item {
                    id: dialogContentSlot
                    parent: root.isFullscreen ? fsContentHost : basicContentHost
                    width: parent.width
                    implicitHeight: childrenRect.height
                    }
                    }
                    }
