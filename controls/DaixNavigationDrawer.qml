import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    property string variant: "modal" // "modal" | "standard"
    property bool open: false
    property string headline: ""
    property string supportingText: ""
    property var items: []
    property int selectedIndex: 0
    property int drawerWidth: DaixToken.dp(360)
    property bool dismissOnScrimClick: true
    property bool closeOnEscape: true
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    property string labelRole: "label"
    property string iconRole: "icon"
    property string activeIconRole: "activeIcon"
    property string badgeRole: "badge"
    property string sectionRole: "section"
    property string dividerRole: "divider"

    default property alias footerContent: drawerFooterSlot.data

    signal itemSelected(int index, var itemData)
    signal opened()
    signal closed()

    readonly property bool isModal: root.variant === "modal"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int itemHeight: DaixToken.dp(56)
    readonly property int minTouchTarget: DaixToken.dp(48)

    readonly property int overlayWidth: {
        if (root.width > 0) return root.width
        var p = root.parent
        while (p) {
            if (p.width > 0) return p.width
            p = p.parent
        }
        return DaixToken.dp(360)
    }

    readonly property int effectiveDrawerHeight: {
        if (root.height > 0) return root.height
        var p = root.parent
        while (p) {
            if (p.height > 0) return p.height
            p = p.parent
        }
        return DaixToken.dp(600)
    }

    readonly property int itemCount: {
        if (!items) return 0
        if (items.count !== undefined) return items.count
        if (items.length !== undefined) return items.length
        return 0
    }

    readonly property int effectiveDrawerWidth: {
        var avail = root.overlayWidth
        if (root.isModal) {
            return Math.min(root.drawerWidth, Math.max(DaixToken.dp(240), avail - DaixToken.dp(56)))
        }
        return Math.min(root.drawerWidth, avail)
    }

    property real openFactor: root.open ? 1.0 : 0.0
    Behavior on openFactor {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 3.8
            damping: 0.35
            epsilon: 0.005
        }
    }

    onOpenChanged: {
        if (root.open) {
            root.opened()
        } else {
            root.closed()
        }
    }

    readonly property int overshootSkirt: DaixToken.dp(24)
    readonly property real clampedOpen: Math.max(0.0, Math.min(1.06, root.openFactor))
    readonly property real slideOffsetX: {
        var hiddenDist = root.effectiveDrawerWidth + DaixToken.dp(12)
        var restOffset = (1.0 - clampedOpen) * hiddenDist
        return root.isRtl ? restOffset : -restOffset
    }

    implicitWidth: root.isModal
        ? root.overlayWidth
        : (root.open ? root.effectiveDrawerWidth : 0)
    implicitHeight: root.effectiveDrawerHeight
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0
    visible: openFactor > 0.005 || root.open

    function _itemAt(idx) {
        if (!items || idx < 0 || idx >= itemCount) return null
        if (typeof items.get === "function") return items.get(idx)
        return items[idx]
    }

    function _roleVal(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") {
            return role === root.labelRole ? item : fallback
        }
        if (item[role] !== undefined) return item[role]
        if (role === "label" && item.text !== undefined) return item.text
        if (role === "icon" && item.glyph !== undefined) return item.glyph
        if (role === "activeIcon" && item.activeGlyph !== undefined) return item.activeGlyph
        if (role === "badge" && item.count !== undefined) return item.count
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

    function selectItem(idx) {
        if (root.disabled || idx < 0 || idx >= itemCount) return
        var data = _itemAt(idx)
        if (data && data.disabled) return
        root.selectedIndex = idx
        root.itemSelected(idx, data)
        if (root.isModal) {
            root.open = false
        }
    }

    function openDrawer() {
        if (root.disabled) return
        root.open = true
    }

    function closeDrawer() {
        root.open = false
    }

    // Scrim заполняет 100% доступной ширины и высоты окна (M3 scrim 0.32)
    Rectangle {
        id: scrim
        visible: root.isModal
        x: 0
        y: 0
        width: root.overlayWidth
        height: root.effectiveDrawerHeight
        color: DaixTheme.scrim
        opacity: Math.max(0.0, Math.min(0.32, 0.32 * root.openFactor))

        MouseArea {
            anchors.fill: parent
            enabled: root.open && root.dismissOnScrimClick
            Keys.onEscapePressed: {
                if (root.closeOnEscape) root.closeDrawer()
            }
            onClicked: root.closeDrawer()
        }
    }

    Item {
        id: drawerPanel
        x: (root.isRtl ? (root.overlayWidth - width) : 0) + root.slideOffsetX
        y: 0
        width: root.effectiveDrawerWidth
        height: root.effectiveDrawerHeight

        // Аппаратный GPU-фон на DaixRectangle (с "юбкой" у края экрана для spring overshoot)
        DaixRectangle {
            id: drawerBg
            x: root.isRtl ? 0 : -root.overshootSkirt
            y: 0
            width: parent.width + root.overshootSkirt
            height: parent.height
            fillColor: DaixTheme.surfaceContainerLow
            borderWidth: root.isModal ? 0 : DaixToken.dp(1)
            borderColor: root.isModal ? "transparent" : DaixTheme.outlineVariant
            topLeftRadius: root.isRtl ? DaixToken.dp(28) : 0
            bottomLeftRadius: root.isRtl ? DaixToken.dp(28) : 0
            topRightRadius: root.isRtl ? 0 : DaixToken.dp(28)
            bottomRightRadius: root.isRtl ? 0 : DaixToken.dp(28)
        }

        Column {
            id: drawerLayout
            anchors.fill: parent
            spacing: 0

            Column {
                id: headerBlock
                visible: root.headline !== "" || root.supportingText !== ""
                width: parent.width
                topPadding: DaixToken.dp(20)
                bottomPadding: DaixToken.dp(12)
                leftPadding: DaixToken.dp(28)
                rightPadding: DaixToken.dp(28)
                spacing: DaixToken.dp(4)

                Text {
                    visible: root.headline !== ""
                    width: parent.width - DaixToken.dp(56)
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.headline
                    color: DaixTheme.onSurfaceVariant
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.titleSmall.pixelSize
                    font.weight: DaixType.titleSmall.emphasizedWeight
                    font.letterSpacing: DaixType.titleSmall.emphasizedLetterSpacing
                    elide: Text.ElideRight
                }

                Text {
                    visible: root.supportingText !== ""
                    width: parent.width - DaixToken.dp(56)
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.supportingText
                    color: DaixTheme.onSurfaceVariant
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.bodyMedium.pixelSize
                    font.weight: DaixType.bodyMedium.fontWeight
                    font.letterSpacing: DaixType.bodyMedium.letterSpacing
                    elide: Text.ElideRight
                }
            }

            Flickable {
                id: itemsFlick
                width: parent.width
                height: Math.max(
                    0,
                    parent.height
                        - (headerBlock.visible ? headerBlock.implicitHeight : DaixToken.dp(12))
                        - (drawerFooterSlot.implicitHeight > 0 ? (drawerFooterSlot.implicitHeight + DaixToken.dp(8)) : DaixToken.dp(12))
                )
                contentWidth: width
                contentHeight: itemsCol.implicitHeight + DaixToken.dp(8)
                clip: true

                Column {
                    id: itemsCol
                    width: itemsFlick.width
                    spacing: DaixToken.dp(2)

                    Repeater {
                        id: navRepeater
                        model: root.itemCount

                        delegate: Item {
                            id: navEntry

                            readonly property var entryData: root._itemAt(index)
                            readonly property bool isDivider: Boolean(root._roleVal(entryData, root.dividerRole, false))
                            readonly property string sectionTitle: String(root._roleVal(entryData, root.sectionRole, ""))
                            readonly property bool isSectionHeader: !isDivider && sectionTitle !== "" && String(root._roleVal(entryData, root.labelRole, "")) === ""
                            readonly property string itemLabel: String(root._roleVal(entryData, root.labelRole, ""))
                            readonly property string itemBadge: {
                                var b = root._roleVal(entryData, root.badgeRole, "")
                                return (b !== undefined && b !== null && String(b) !== "") ? String(b) : ""
                                }
                                readonly property bool itemDisabled: root.disabled || Boolean(entryData && entryData.disabled)
                                readonly property bool selected: !isDivider && !isSectionHeader && (index === root.selectedIndex)
                                readonly property string rawIcon: selected
                                ? String(root._roleVal(entryData, root.activeIconRole, root._roleVal(entryData, root.iconRole, "")))
                                : String(root._roleVal(entryData, root.iconRole, ""))
                                width: itemsCol.width
                                height: isDivider
                                ? DaixToken.dp(17)
                                : (isSectionHeader ? DaixToken.dp(36) : root.itemHeight)
                                opacity: itemDisabled ? DaixToken.disabledContentOpacity : 1.0
                                Rectangle {
                                visible: navEntry.isDivider
                                anchors.verticalCenter: parent.verticalCenter
                                x: DaixToken.dp(28)
                                width: Math.max(0, parent.width - DaixToken.dp(56))
                                height: DaixToken.dp(1)
                                color: DaixTheme.outlineVariant
                                }
                                Text {
                                visible: navEntry.isSectionHeader
                                anchors.verticalCenter: parent.verticalCenter
                                x: DaixToken.dp(28)
                                width: Math.max(0, parent.width - DaixToken.dp(56))
                                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                                text: navEntry.sectionTitle
                                color: DaixTheme.onSurfaceVariant
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleSmall.pixelSize
                                font.weight: DaixType.titleSmall.emphasizedWeight
                                font.letterSpacing: DaixType.titleSmall.emphasizedLetterSpacing
                                elide: Text.ElideRight
                                }
                                Item {
                                id: entryVisualItem
                                visible: !navEntry.isDivider && !navEntry.isSectionHeader
                                anchors.fill: parent
                                // Активная пилюля M3 (secondaryContainer)
                                Rectangle {
                                id: activePill
                                x: DaixToken.dp(12)
                                y: DaixToken.dp(4)
                                width: Math.max(0, parent.width - DaixToken.dp(24))
                                height: Math.max(0, parent.height - DaixToken.dp(8))
                                radius: height * 0.5
                                color: DaixTheme.secondaryContainer
                                opacity: navEntry.selected ? 1.0 : 0.0
                                Behavior on opacity {
                                enabled: !root.reduceMotion
                                NumberAnimation {
                                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                                easing.type: DaixMotion.active.effectsFast.easingType
                                }
                                }
                                }
                                // State Layer (hover / pressed) в форме пилюли M3E
                                Rectangle {
                                x: DaixToken.dp(12)
                                y: DaixToken.dp(4)
                                width: Math.max(0, parent.width - DaixToken.dp(24))
                                height: Math.max(0, parent.height - DaixToken.dp(8))
                                radius: height * 0.5
                                color: navEntry.selected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurface
                                opacity: {
                                if (navEntry.itemDisabled) return 0.0
                                if (itemMouse.pressed) return DaixToken.pressedOpacity
                                if (itemMouse.isHovered) return DaixToken.hoverOpacity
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
                                anchors.fill: parent
                                anchors.leftMargin: DaixToken.dp(28)
                                anchors.rightMargin: DaixToken.dp(24)
                                spacing: DaixToken.dp(12)
                                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                                DaixIcon {
                                visible: navEntry.rawIcon !== ""
                                anchors.verticalCenter: parent.verticalCenter
                                size: DaixToken.dp(24)
                                source: root._isIconUrl(navEntry.rawIcon) ? navEntry.rawIcon : ""
                                glyph: root._isIconUrl(navEntry.rawIcon) ? "" : navEntry.rawIcon
                                color: navEntry.selected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
                                reduceMotion: root.reduceMotion
                                }
                                Text {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(0, parent.width - (navEntry.rawIcon !== "" ? DaixToken.dp(36) : 0) - (navEntry.itemBadge !== "" ? DaixToken.dp(44) : 0))
                                text: navEntry.itemLabel
                                color: navEntry.selected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.labelLarge.pixelSize
                                font.weight: navEntry.selected ? DaixType.labelLarge.emphasizedWeight : DaixType.labelLarge.fontWeight
                                font.letterSpacing: DaixType.labelLarge.letterSpacing
                                elide: Text.ElideRight
                                }
                                Text {
                                visible: navEntry.itemBadge !== ""
                                anchors.verticalCenter: parent.verticalCenter
                                text: navEntry.itemBadge
                                color: navEntry.selected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.labelLarge.pixelSize
                                font.weight: DaixType.labelLarge.emphasizedWeight
                                }
                                }
                                MouseArea {
                                id: itemMouse
                                anchors.fill: parent
                                enabled: !navEntry.itemDisabled
                                hoverEnabled: true
                                property bool isHovered: false
                                onEntered: isHovered = true
                                onExited: isHovered = false
                                onCanceled: isHovered = false
                                onClicked: {
                                isHovered = false
                                root.selectItem(index)
                                }
                                }
                                }
                                }
                                }
                                }
                                }
                                Item {
                                id: drawerFooterSlot
                                width: parent.width
                                implicitHeight: childrenRect.height
                                height: implicitHeight
                                }
                                }
                                }
                                }
