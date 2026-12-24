import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    property string variant: "modal" // "modal" | "standard"
    property bool open: false
    property string title: ""
    property string subtitle: ""
    property string closeIcon: "✕"
    property bool showDragHandle: true
    property bool showCloseButton: false
    property bool dismissOnScrimClick: true
    property bool reduceMotion: DaixMotion.reduceMotion

    // Если preferredHeight <= 0 — считаем по контенту, иначе берём заданную высоту с зажимом по потолку
    property int preferredHeight: DaixToken.dp(320)
    property int minSheetHeight: DaixToken.dp(120)
    property int maxSheetHeight: DaixToken.dp(520)

    default property alias content: sheetContentSlot.data

    signal opened()
    signal closed()

    readonly property bool isModal: root.variant === "modal"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int availableHeight: {
        if (root.height > 0) return root.height
        var p = root.parent
        while (p) {
            if (p.height > 0) return p.height
            p = p.parent
        }
        return DaixToken.dp(600)
    }

    readonly property int availableWidth: {
        if (root.width > 0) return root.width
        var p = root.parent
        while (p) {
            if (p.width > 0) return p.width
            p = p.parent
        }
        return DaixToken.dp(360)
    }


    // По канону M3 / M3E максимальная ширина шторки на широких экранах — 640 dp
    readonly property int resolvedSheetWidth: Math.min(root.availableWidth, DaixToken.dp(640))

    readonly property int contentDesiredHeight: {
        var hdrH = headerBlock.visible ? (headerBlock.implicitHeight + DaixToken.dp(8)) : 0
        var hdlH = root.showDragHandle ? dragHandleHost.height : DaixToken.dp(12)
        return hdlH + hdrH + sheetContentSlot.implicitHeight + DaixToken.dp(16)
    }

    readonly property int clampedSheetHeight: {
        var rawH = preferredHeight > 0 ? preferredHeight : contentDesiredHeight
        var maxAllowed = Math.max(root.minSheetHeight, root.availableHeight - DaixToken.dp(16))
        var ceiling = Math.min(root.maxSheetHeight, maxAllowed)
        return Math.max(root.minSheetHeight, Math.min(ceiling, rawH))
    }

    // Нативная пружинная анимация открытия/закрытия с живым overshoot M3E
    property real openFactor: root.open ? 1.0 : 0.0
    Behavior on openFactor {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 3.8
            damping: 0.34
            epsilon: 0.005
        }
    }

    property real dragOffsetY: 0.0
    property bool isDraggingSheet: false
    Behavior on dragOffsetY {
        enabled: !root.isDraggingSheet && !root.reduceMotion
        SpringAnimation {
            spring: 4.5
            damping: 0.36
            epsilon: 0.5
        }
    }

    onOpenChanged: {
        if (!root.open) {
            isDraggingSheet = false
            dragOffsetY = 0.0
            root.closed()
        } else {
            root.opened()
        }
    }

    // Запас снизу (24 dp) прикрывает нижний край при пружинном overshoot вверх
    readonly property int overshootSkirt: DaixToken.dp(24)
    readonly property real clampedOpenFactor: Math.max(0.0, Math.min(1.08, root.openFactor))
    readonly property real sheetTranslateY: {
        var baseOffset = (root.clampedSheetHeight + DaixToken.dp(8)) * (1.0 - clampedOpenFactor)
        return baseOffset + root.dragOffsetY
    }

    implicitWidth: root.availableWidth
    implicitHeight: root.isModal
        ? root.availableHeight
        : Math.max(0, (root.clampedSheetHeight - root.dragOffsetY) * Math.max(0.0, Math.min(1.0, root.openFactor)))

    visible: openFactor > 0.005 || root.open || root.isDraggingSheet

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

    function openSheet() {
        if (root.open) return
        root.open = true
    }

    function closeSheet() {
        if (!root.open) return
        root.open = false
    }

    // Затемняющий фон для модального режима (M3 scrim 0.32)
    Rectangle {
        id: modalScrim
        visible: root.isModal && (root.openFactor > 0.005 || root.open)
        x: 0
        y: 0
        width: root.availableWidth
        height: root.availableHeight
        color: DaixTheme.scrim
        opacity: Math.max(0.0, Math.min(0.32, 0.32 * root.openFactor * (1.0 - Math.min(1.0, root.dragOffsetY / Math.max(1, root.clampedSheetHeight)))))

        MouseArea {
            anchors.fill: parent
            enabled: root.isModal && root.open && root.dismissOnScrimClick
            onClicked: root.closeSheet()
        }
    }

    // Контейнер шторки центрирован по ширине (до 640 dp) и прижат к низу
    Item {
        id: sheetSurface
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.isModal ? (root.availableHeight - height) : 0
        width: root.resolvedSheetWidth
        height: root.clampedSheetHeight
        transform: Translate {
            x: 0
            y: root.sheetTranslateY
        }

        // Аппаратный фон на DaixRectangle с "юбкой" снизу против щели при пружинном отскоке
        DaixRectangle {
            id: sheetBg
            x: 0
            y: 0
            width: parent.width
            height: parent.height + root.overshootSkirt
            fillColor: DaixTheme.surfaceContainerLow
            borderWidth: root.isModal ? 0 : DaixToken.dp(1)
            borderColor: root.isModal ? "transparent" : DaixTheme.outlineVariant
            topLeftRadius: DaixToken.dp(28)
            topRightRadius: DaixToken.dp(28)
            bottomLeftRadius: 0
            bottomRightRadius: 0
        }


        // Зона перетаскивания (охватывает и ручку, и шапку шторки для удобного свайпа вниз)
        MouseArea {
            id: sheetDragArea
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: headerBlock.visible
                ? (headerBlock.y + headerBlock.height)
                : (root.showDragHandle ? dragHandleHost.height : DaixToken.dp(24))
            enabled: root.open || root.isDraggingSheet

            property real pressStartY: 0

            onPressed: {
                pressStartY = mouseY
                root.isDraggingSheet = true
            }

            onPositionChanged: {
                if (pressed && root.isDraggingSheet) {
                    var deltaY = mouseY - pressStartY
                    root.dragOffsetY = Math.max(0.0, deltaY)
                }
            }

            onReleased: {
                var dismissThreshold = root.clampedSheetHeight * 0.35
                var shouldClose = root.dragOffsetY > dismissThreshold
                root.isDraggingSheet = false
                root.dragOffsetY = 0.0
                if (shouldClose) {
                    root.closeSheet()
                }
            }

            onCanceled: {
                root.isDraggingSheet = false
                root.dragOffsetY = 0.0
            }
        }

        // Ручка перетаскивания (32x4 dp, touch target 48 dp)
        Item {
            id: dragHandleHost
            visible: root.showDragHandle
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            width: DaixToken.dp(64)
            height: DaixToken.dp(48)

            Rectangle {
                anchors.centerIn: parent
                width: DaixToken.dp(32)
                height: DaixToken.dp(4)
                radius: DaixToken.dp(2)
                color: DaixTheme.onSurfaceVariant
                opacity: 0.45
            }
        }

        // Шапка шторки
        Item {
            id: headerBlock
            visible: root.title !== "" || root.subtitle !== "" || root.showCloseButton
            anchors.top: root.showDragHandle ? dragHandleHost.bottom : parent.top
            anchors.topMargin: root.showDragHandle ? 0 : DaixToken.dp(12)
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: DaixToken.dp(16)
            anchors.rightMargin: DaixToken.dp(16)
            implicitHeight: Math.max(DaixToken.dp(48), titleCol.implicitHeight)
            height: implicitHeight

            Column {
                id: titleCol
                anchors.verticalCenter: parent.verticalCenter
                x: root.isRtl && root.showCloseButton ? DaixToken.dp(48) : 0
                width: Math.max(0, parent.width - (root.showCloseButton ? DaixToken.dp(52) : 0))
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
                    z: 2
                    Rectangle {
                    anchors.centerIn: parent
                    width: DaixToken.dp(40)
                    height: DaixToken.dp(40)
                    radius: height * 0.5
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
                    easing.type: Easing.OutCubic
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
                    Keys.onReturnPressed: root.closeSheet()
                    Keys.onSpacePressed: root.closeSheet()
                    onClicked: {
                    isHovered = false
                    root.closeSheet()
                    }
                    }
                    }
                    }
                    // Содержимое шторки
                    Flickable {
                    id: sheetFlickable
                    anchors.top: headerBlock.visible ? headerBlock.bottom : (root.showDragHandle ? dragHandleHost.bottom : parent.top)
                    anchors.topMargin: DaixToken.dp(8)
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
