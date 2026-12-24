import QtQuick 2.12
import "../core"

Item {
    id: root

    property var model: []
    property int currentIndex: 0
    property bool expanded: false
    property bool modal: false
    property bool dismissOnScrimClick: true
    property bool closeOnEscape: true
    property bool hidden: false
    property bool showMenuButton: false
    property string menuIcon: "☰"
    property string closeMenuIcon: "✕"
    property bool showHeader: false
    property string headerIcon: ""
    property string headerLabel: ""
    property string alignment: "top" // "top" | "center" | "bottom"
    property bool reduceMotion: DaixMotion.reduceMotion

    // Кастомный слот для FAB/кнопки сверху (аналог header = { ... } в Jetpack Compose)
    property alias headerContent: customHeaderSlot.data

    property string labelRole: "label"
    property string iconRole: "icon"
    property string activeIconRole: "activeIcon"
    property string badgeRole: "badge"
    property string disabledRole: "disabled"

    signal itemClicked(int index, var itemData)
    signal selectionChanged(int index)
    signal headerClicked()
    signal menuClicked()

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int count: !model ? 0 : (model.count !== undefined ? model.count : (model.length !== undefined ? model.length : 0))

    property int collapsedWidth: DaixToken.dp(96)
    property int expandedWidth: DaixToken.dp(240)

    readonly property int targetWidth: root.hidden ? 0 : (root.expanded ? root.expandedWidth : root.collapsedWidth)
    property real animWidth: targetWidth
    Behavior on animWidth {
        enabled: !root.reduceMotion
        SpringAnimation { spring: 4.5; damping: 0.40; epsilon: 0.5 }
    }

    readonly property bool isExpandedLayout: animWidth > (collapsedWidth + expandedWidth) * 0.5

    implicitWidth: root.modal ? DaixToken.dp(360) : Math.max(0, Math.round(animWidth))
    implicitHeight: Math.max(DaixToken.dp(240), topHeaderCol.implicitHeight + destCol.implicitHeight + DaixToken.dp(32))
    visible: animWidth > 1 || !root.hidden

    function _itemAt(idx) {
        if (!model || idx < 0 || idx >= count) return null
        return typeof model.get === "function" ? model.get(idx) : model[idx]
    }

    function _roleValue(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") return role === root.labelRole ? item : fallback
        if (item[role] !== undefined) return item[role]
        if (role === "label") return item.title !== undefined ? item.title : (item.text !== undefined ? item.text : fallback)
        if (role === "icon" && item.leadingIcon !== undefined) return item.leadingIcon
        if (role === "activeIcon" && item.activeGlyph !== undefined) return item.activeGlyph
        return fallback
    }

    function _isIconUrl(val) {
        if (!val) return false
        var s = String(val)
        return s.indexOf("://") !== -1 || s.indexOf("qrc:") === 0 || s.indexOf("/") === 0 || s.indexOf(".svg") !== -1 || s.indexOf(".png") !== -1
    }

    function _isDisabled(item) { return Boolean(_roleValue(item, root.disabledRole, false)) }

    function _select(idx) {
        if (idx < 0 || idx >= root.count || _isDisabled(_itemAt(idx))) return
        if (root.currentIndex !== idx) {
            root.currentIndex = idx
            root.selectionChanged(idx)
        }
        root.itemClicked(idx, _itemAt(idx))
        if (root.modal && root.expanded) root.expanded = false
    }

    function _nextEnabled(startIdx, step) {
        if (root.count <= 0) return -1
        for (var i = 1; i <= root.count; i++) {
            var c = (startIdx + step * i + root.count * 4) % root.count
            if (!_isDisabled(_itemAt(c))) return c
        }
        return -1
    }

    // M3 Scrim (0.32) для модального Expanded Rail
    Rectangle {
        visible: root.modal && root.isExpandedLayout
        anchors.fill: parent
        color: DaixTheme.scrim
        opacity: 0.32
        MouseArea {
            anchors.fill: parent
            enabled: root.dismissOnScrimClick
            onClicked: root.expanded = false
        }
    }

    // Контейнер рейки
    Rectangle {
        id: railBg
        x: root.isRtl ? (parent.width - width) : 0
        y: 0
        width: Math.max(0, Math.round(root.animWidth))
        height: parent.height
        radius: (root.modal && root.isExpandedLayout) ? DaixToken.radiusLg : 0
        color: (root.modal && root.isExpandedLayout) ? DaixTheme.surfaceContainer : DaixTheme.surface
        clip: true

        Rectangle {
            visible: !root.modal
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            x: root.isRtl ? 0 : (parent.width - width)
            width: DaixToken.dp(1)
            color: DaixTheme.outlineVariant
        }

        // Верхняя секция на готовых компонентах: DaixIconButton + DaixFloatingActionButton + customHeaderSlot
        Column {
            id: topHeaderCol
            anchors.top: parent.top
            anchors.topMargin: DaixToken.dp(12)
            anchors.left: parent.left
            anchors.right: parent.right
            spacing: DaixToken.dp(12)

            DaixIconButton {
                visible: root.showMenuButton
                x: root.isExpandedLayout
                    ? (root.isRtl ? (parent.width - width - DaixToken.dp(16)) : DaixToken.dp(16))
                    : Math.round((parent.width - width) * 0.5)
                variant: "standard"
                size: "small"
                glyph: root.isExpandedLayout ? root.closeMenuIcon : root.menuIcon
                reduceMotion: root.reduceMotion
                onClicked: {
                    root.menuClicked()
                    root.expanded = !root.expanded
                }
            }

            DaixFloatingActionButton {
                visible: root.showHeader
                x: root.isExpandedLayout
                    ? (root.isRtl ? (parent.width - width - DaixToken.dp(12)) : DaixToken.dp(12))
                    : Math.round((parent.width - width) * 0.5)
                sizeVariant: "standard"
                variant: "primaryContainer"
                glyph: root.headerIcon
                text: root.headerLabel
                expanded: root.isExpandedLayout
                reduceMotion: root.reduceMotion
                onClicked: root.headerClicked()
            }

            Item {
                id: customHeaderSlot
                visible: children.length > 0
                x: root.isExpandedLayout
                    ? (root.isRtl ? (parent.width - width - DaixToken.dp(12)) : DaixToken.dp(12))
                    : Math.round((parent.width - width) * 0.5)
                width: childrenRect.width
                height: childrenRect.height
            }
        }

        // Контейнер пунктов навигации с выравниванием top / center / bottom
        Item {
            anchors.top: topHeaderCol.bottom
            anchors.topMargin: (root.showMenuButton || root.showHeader || customHeaderSlot.visible) ? DaixToken.dp(16) : 0
            anchors.bottom: parent.bottom
            anchors.bottomMargin: DaixToken.dp(12)
            anchors.left: parent.left
            anchors.right: parent.right

            Column {
                id: destCol
                width: parent.width
                spacing: DaixToken.dp(4)
                y: {
                    var free = Math.max(0, parent.height - implicitHeight)
                    if (root.alignment === "center") return free * 0.5
                    if (root.alignment === "bottom") return free
                    return 0
                }

                Repeater {
                    id: railRepeater
                    model: root.count

                    delegate: Item {
                        id: railItem
                        readonly property var rawItem: root._itemAt(index)
                        readonly property string itemLabel: String(root._roleValue(rawItem, root.labelRole, ""))
                        readonly property string baseIcon: String(root._roleValue(rawItem, root.iconRole, ""))
                        readonly property string selIcon: String(root._roleValue(rawItem, root.activeIconRole, baseIcon))
                        readonly property string itemIcon: isSelected ? selIcon : baseIcon
                        readonly property string itemBadge: {
                            var b = root._roleValue(rawItem, root.badgeRole, "")
                            return (b !== null && b !== undefined) ? String(b) : ""
                        }
                        readonly property bool isDotBadge: itemBadge === "•" || itemBadge === "true"
                        readonly property bool isDisabled: root._isDisabled(rawItem)
                        readonly property bool isSelected: root.currentIndex === index

                        function focusItem() { itemMouse.hasKeyboardFocus = true; itemMouse.forceActiveFocus(Qt.TabFocusReason) }

                        width: parent.width
                        height: root.isExpandedLayout ? DaixToken.dp(56) : DaixToken.dp(64)
                        opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0

                        property real pillScale: isSelected ? 1.0 : 0.4
                        Behavior on pillScale { enabled: !root.reduceMotion; SpringAnimation { spring: 4.8; damping: 0.36; epsilon: 0.01 } }

                        readonly property real pillW: root.isExpandedLayout ? Math.max(0, parent.width - DaixToken.dp(24)) : DaixToken.dp(56)
                        readonly property real pillH: root.isExpandedLayout ? DaixToken.dp(56) : DaixToken.dp(32)
                        readonly property real pillX: root.isExpandedLayout ? DaixToken.dp(12) : Math.round((parent.width - pillW) * 0.5)
                        readonly property real pillY: root.isExpandedLayout ? 0 : DaixToken.dp(6)
                        // Фокус-ринг M3 Accessibility
                        Rectangle {
                        visible: itemMouse.activeFocus && itemMouse.hasKeyboardFocus && !itemMouse.pressed && !isDisabled
                        x: railItem.pillX - DaixToken.dp(4)
                        y: railItem.pillY - DaixToken.dp(4)
                        width: railItem.pillW + DaixToken.dp(8)
                        height: railItem.pillH + DaixToken.dp(8)
                        radius: height * 0.5
                        color: "transparent"
                        border.width: DaixToken.dp(3)
                        border.color: DaixTheme.secondary
                        }
                        // Активная пилюля M3E
                        Rectangle {
                        visible: isSelected
                        x: railItem.pillX + railItem.pillW * 0.5 * (1.0 - railItem.pillScale)
                        y: railItem.pillY
                        width: railItem.pillW * railItem.pillScale
                        height: railItem.pillH
                        radius: height * 0.5
                        color: DaixTheme.secondaryContainer
                        }
                        // State Layer (hover / pressed)
                        Rectangle {
                        x: railItem.pillX
                        y: railItem.pillY
                        width: railItem.pillW
                        height: railItem.pillH
                        radius: height * 0.5
                        color: isSelected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurface
                        opacity: isDisabled ? 0.0 : (itemMouse.pressed ? DaixToken.pressedOpacity : (itemMouse.isHovered ? DaixToken.hoverOpacity : 0.0))
                        }
                        // Collapsed Layout (DaixIcon + DaixBadge + labelMedium цветом onSurface)
                        Column {
                        visible: !root.isExpandedLayout
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: DaixToken.dp(6)
                        spacing: DaixToken.dp(4)
                        Item {
                        width: DaixToken.dp(56)
                        height: DaixToken.dp(32)
                        anchors.horizontalCenter: parent.horizontalCenter
                        DaixIcon {
                        anchors.centerIn: parent
                        size: DaixToken.dp(24)
                        source: root._isIconUrl(railItem.itemIcon) ? railItem.itemIcon : ""
                        glyph: root._isIconUrl(railItem.itemIcon) ? "" : railItem.itemIcon
                        color: isSelected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
                        reduceMotion: root.reduceMotion
                        }
                        DaixBadge {
                        visible: railItem.itemBadge !== ""
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: railItem.isDotBadge ? DaixToken.dp(4) : DaixToken.dp(2)
                        anchors.rightMargin: railItem.isDotBadge ? DaixToken.dp(14) : DaixToken.dp(6)
                        text: railItem.isDotBadge ? "" : railItem.itemBadge
                        reduceMotion: root.reduceMotion
                        }
                        }
                        Text {
                        visible: railItem.itemLabel !== ""
                        width: railItem.width - DaixToken.dp(8)
                        anchors.horizontalCenter: parent.horizontalCenter
                        horizontalAlignment: Text.AlignHCenter
                        text: railItem.itemLabel
                        color: isSelected ? DaixTheme.onSurface : DaixTheme.onSurfaceVariant
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.labelMedium.pixelSize
                        font.weight: isSelected ? DaixType.labelMedium.emphasizedWeight : DaixType.labelMedium.fontWeight
                        elide: Text.ElideRight
                        }
                        }
                        // Expanded Layout (DaixIcon + labelLarge + DaixBadge внутри капсулы 56 dp)
                        Row {
                        visible: root.isExpandedLayout
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.leftMargin: DaixToken.dp(28)
                        anchors.rightMargin: DaixToken.dp(28)
                        spacing: DaixToken.dp(12)
                        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                        DaixIcon {
                        anchors.verticalCenter: parent.verticalCenter
                        size: DaixToken.dp(24)
                        source: root._isIconUrl(railItem.itemIcon) ? railItem.itemIcon : ""
                        glyph: root._isIconUrl(railItem.itemIcon) ? "" : railItem.itemIcon
                        color: isSelected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
                        reduceMotion: root.reduceMotion
                        }
                        Text {
                        visible: railItem.itemLabel !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width - DaixToken.dp(36) - (eBadge.visible ? eBadge.width + DaixToken.dp(12) : 0))
                        horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                        text: railItem.itemLabel
                        color: isSelected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.labelLarge.pixelSize
                        font.weight: isSelected ? DaixType.labelLarge.emphasizedWeight : DaixType.labelLarge.fontWeight
                        elide: Text.ElideRight
                        }
                        DaixBadge {
                        id: eBadge
                        visible: railItem.itemBadge !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: railItem.isDotBadge ? "" : railItem.itemBadge
                        reduceMotion: root.reduceMotion
                        }
                        }
                        MouseArea {
                        id: itemMouse
                        anchors.fill: parent
                        enabled: !isDisabled
                        hoverEnabled: true
                        property bool isHovered: false
                        property bool hasKeyboardFocus: false
                        onActiveFocusChanged: if (!activeFocus) hasKeyboardFocus = false
                        onEntered: isHovered = true
                        onExited: isHovered = false
                        onCanceled: isHovered = false
                        onPressed: hasKeyboardFocus = false
                        onClicked: { isHovered = false; root._select(index) }
                        Keys.onUpPressed: { var p = root._nextEnabled(index, -1); if (p >= 0 && railRepeater.itemAt(p)) railRepeater.itemAt(p).focusItem() }
                        Keys.onDownPressed: { var n = root._nextEnabled(index, 1); if (n >= 0 && railRepeater.itemAt(n)) railRepeater.itemAt(n).focusItem() }
                        Keys.onEscapePressed: { if (root.modal && root.expanded && root.closeOnEscape) root.expanded = false }
                        Keys.onReturnPressed: { railItem.focusItem(); root._select(index) }
                        Keys.onSpacePressed: { railItem.focusItem(); root._select(index) }
                        }
                        }
                        }
                        }
                        }
                        }
                        }
