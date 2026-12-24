import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    // Данные и выбор
    property var model: []
    property int currentIndex: -1
    property bool allowDeselect: true
    property bool segmented: true
    property bool showDividers: false
    property bool showSelectionIndicator: false
    property bool compact: false
    property bool reduceMotion: DaixMotion.reduceMotion
    property string subheader: ""

    // Ключи ролей для JS-объектов, ListModel или QAbstractListModel
    property string titleRole: "title"
    property string subtitleRole: "subtitle"
    property string metaRole: "meta"
    property string iconRole: "icon"
    property string avatarRole: "avatar"
    property string selectedRole: "selected"
    property string disabledRole: "disabled"

    signal itemClicked(int index, var itemData)
    signal selectionChanged(int index)

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    readonly property int segmentGap: root.segmented ? DaixToken.dp(2) : 0
    readonly property int oneLineHeight: root.compact ? DaixToken.dp(52) : DaixToken.dp(56)
    readonly property int twoLineHeight: DaixToken.dp(72)
    readonly property int threeLineHeight: DaixToken.dp(88)
    readonly property int subheaderHeight: root.subheader !== ""
        ? (root.compact ? DaixToken.dp(40) : DaixToken.dp(48)) + DaixToken.dp(8)
        : 0

    implicitWidth: DaixToken.dp(320)
    implicitHeight: {
        var h = root.subheaderHeight
        if (root.count <= 0) return h
        for (var i = 0; i < root.count; i++) {
            var it = _itemAt(i)
            var sub = String(_roleValue(it, root.subtitleRole, ""))
            h += _rowHeightForSubtitle(sub)
            if (i < root.count - 1) {
                h += root.segmentGap
            }
        }
        return h
    }

    function _rowHeightForSubtitle(subText) {
        if (!subText || subText.length === 0) return root.oneLineHeight
        if (subText.length > 56) return root.threeLineHeight
        return root.twoLineHeight
    }

    function _itemAt(idx) {
        if (!model || idx < 0 || idx >= count) return null
        if (typeof model.get === "function") return model.get(idx)
        return model[idx]
    }

    function _roleValue(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") {
            return role === root.titleRole ? item : fallback
        }
        if (item[role] !== undefined) return item[role]
        if (role === "title" && item.text !== undefined) return item.text
        if (role === "subtitle" && item.supportingText !== undefined) return item.supportingText
        if (role === "meta" && item.trailingText !== undefined) return item.trailingText
        if (role === "icon" && item.leadingIcon !== undefined) return item.leadingIcon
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

    function _isRowSelected(idx, item) {
        if (root.currentIndex === idx) return true
        var sel = _roleValue(item, root.selectedRole, false)
        return Boolean(sel)
    }

    function _isRowDisabled(item) {
        return Boolean(_roleValue(item, root.disabledRole, false))
    }

    Column {
        anchors.fill: parent
        spacing: 0

        // Заголовок секции (ListSubheader)
        Item {
            visible: root.subheader !== ""
            width: parent.width
            height: root.subheaderHeight

            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: DaixToken.dp(16)
                anchors.rightMargin: DaixToken.dp(16)
                height: root.compact ? DaixToken.dp(40) : DaixToken.dp(48)
                verticalAlignment: Text.AlignVCenter
                text: root.subheader
                color: DaixTheme.primary
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.titleSmall.pixelSize
                font.weight: DaixType.titleSmall.emphasizedWeight
                font.letterSpacing: DaixType.titleSmall.emphasizedLetterSpacing
                elide: Text.ElideRight
            }
        }

        // Элементы списка
        Column {
            width: parent.width
            spacing: root.segmentGap

            Repeater {
                model: root.count

                delegate: Item {
                    id: listRow

                    readonly property var rawItem: root._itemAt(index)
                    readonly property string itemTitle: String(root._roleValue(rawItem, root.titleRole, ""))
                    readonly property string itemSubtitle: String(root._roleValue(rawItem, root.subtitleRole, ""))
                    readonly property string itemMeta: String(root._roleValue(rawItem, root.metaRole, ""))
                    readonly property string itemIcon: String(root._roleValue(rawItem, root.iconRole, ""))
                    readonly property string itemAvatar: String(root._roleValue(rawItem, root.avatarRole, ""))
                    readonly property bool isSelected: root._isRowSelected(index, rawItem)
                    readonly property bool isDisabled: root._isRowDisabled(rawItem)
                    readonly property bool isPressed: rowMouse.pressed && !isDisabled
                    readonly property bool isMorphed: root.segmented && (isSelected || isPressed)

                    readonly property bool hasAvatar: itemAvatar !== ""
                    readonly property bool hasIcon: !hasAvatar && itemIcon !== ""
                    readonly property bool hasLeadingVisual: hasAvatar || hasIcon
                    readonly property int leadingSlotWidth: hasAvatar
                        ? (DaixToken.dp(40) + DaixToken.dp(16))
                        : (hasIcon ? (DaixToken.dp(24) + DaixToken.dp(16)) : 0)

                    readonly property bool hasTrailing: itemMeta !== "" || (root.showSelectionIndicator && isSelected)
                    readonly property int trailingSlotWidth: hasTrailing ? (trailingRow.implicitWidth + DaixToken.dp(16)) : 0

                    readonly property real baseOuterR: root.compact ? DaixToken.dp(16) : DaixToken.dp(20)
                    readonly property real innerSmallR: DaixToken.dp(4)
                    readonly property real activeMorphR: DaixToken.dp(28)

                    readonly property real topLeftTarget: {
                        if (!root.segmented) return 0
                        if (isMorphed) return activeMorphR
                        if (root.count === 1 || index === 0) return baseOuterR
                        return innerSmallR
                    }
                    readonly property real topRightTarget: {
                        if (!root.segmented) return 0
                        if (isMorphed) return activeMorphR
                        if (root.count === 1 || index === 0) return baseOuterR
                        return innerSmallR
                    }
                    readonly property real bottomLeftTarget: {
                        if (!root.segmented) return 0
                        if (isMorphed) return activeMorphR
                        if (root.count === 1 || index === root.count - 1) return baseOuterR
                        return innerSmallR
                    }
                    readonly property real bottomRightTarget: {
                        if (!root.segmented) return 0
                        if (isMorphed) return activeMorphR
                        if (root.count === 1 || index === root.count - 1) return baseOuterR
                        return innerSmallR
                    }

                    // Пружинная анимация каждого угла на GPU через SpringAnimation
                    property real rTL: topLeftTarget
                    property real rTR: topRightTarget
                    property real rBL: bottomLeftTarget
                    property real rBR: bottomRightTarget

                    Behavior on rTL {
                        enabled: !root.reduceMotion && root.segmented
                        SpringAnimation { spring: 4.5; damping: 0.34; epsilon: 0.25 }
                    }
                    Behavior on rTR {
                        enabled: !root.reduceMotion && root.segmented
                        SpringAnimation { spring: 4.5; damping: 0.34; epsilon: 0.25 }
                    }
                    Behavior on rBL {
                        enabled: !root.reduceMotion && root.segmented
                        SpringAnimation { spring: 4.5; damping: 0.34; epsilon: 0.25 }
                    }
                    Behavior on rBR {
                        enabled: !root.reduceMotion && root.segmented
                        SpringAnimation { spring: 4.5; damping: 0.34; epsilon: 0.25 }
                    }

                    width: parent.width
                    height: root._rowHeightForSubtitle(itemSubtitle)
                    opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0

                    readonly property color bgColor: {
                        if (root.segmented) {
                            return isSelected
                                ? DaixTheme.secondaryContainer
                                : (DaixTheme.darkMode ? DaixTheme.surfaceContainerHigh : DaixTheme.surfaceContainerLowest)
                        }
                        return isSelected ? DaixTheme.secondaryContainer : DaixTheme.surface
                    }

                                readonly property color fgColor: isSelected
                                ? DaixTheme.onSecondaryContainer
                                : DaixTheme.onSurface
                                readonly property color subFgColor: isSelected
                                ? DaixTheme.onSecondaryContainer
                                : DaixTheme.onSurfaceVariant
                                // Фокус-ринг только при клавиатурной навигации
                                Rectangle {
                                visible: rowMouse.activeFocus && rowMouse.hasKeyboardFocus && !rowMouse.pressed && !isDisabled
                                x: -DaixToken.dp(5)
                                y: -DaixToken.dp(5)
                                width: parent.width + DaixToken.dp(10)
                                height: parent.height + DaixToken.dp(10)
                                radius: Math.max(listRow.rTL, listRow.rTR, listRow.rBL, listRow.rBR) + DaixToken.dp(5)
                                color: "transparent"
                                border.width: DaixToken.dp(3)
                                border.color: DaixTheme.secondary
                                z: 2
                                }
                                // Аппаратный GPU-фон + State Layer на DaixRectangle (0 Canvas, 60 FPS)
                                DaixRectangle {
                                id: rowBg
                                anchors.fill: parent
                                fillColor: listRow.bgColor
                                stateLayerColor: listRow.fgColor
                                stateLayerOpacity: {
                                if (isDisabled) return 0.0
                                if (rowMouse.pressed) return DaixToken.pressedOpacity
                                if (rowMouse.isHovered) return DaixToken.hoverOpacity
                                return 0.0
                                }
                                topLeftRadius: listRow.rTL
                                topRightRadius: listRow.rTR
                                bottomLeftRadius: listRow.rBL
                                bottomRightRadius: listRow.rBR
                                }
                                Row {
                                id: contentRow
                                anchors.fill: parent
                                anchors.leftMargin: DaixToken.dp(16)
                                anchors.rightMargin: DaixToken.dp(16)
                                spacing: DaixToken.dp(16)
                                layoutDirection: Qt.RightToLeft === Qt.application.layoutDirection
                                ? Qt.RightToLeft : Qt.LeftToRight
                                // Ведущий аватар (40 dp по спеке M3) или иконка (24 dp)
                                Item {
                                visible: listRow.hasLeadingVisual
                                width: listRow.hasAvatar ? DaixToken.dp(40) : DaixToken.dp(24)
                                height: width
                                anchors.verticalCenter: parent.verticalCenter
                                Rectangle {
                                visible: listRow.hasAvatar
                                anchors.fill: parent
                                radius: width * 0.5
                                color: listRow.isSelected ? DaixTheme.primary : DaixTheme.primaryContainer
                                Text {
                                anchors.centerIn: parent
                                text: listRow.itemAvatar.length > 0 ? listRow.itemAvatar.charAt(0).toUpperCase() : ""
                                color: listRow.isSelected ? DaixTheme.onPrimary : DaixTheme.onPrimaryContainer
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.titleMedium.pixelSize
                                font.weight: DaixType.titleMedium.emphasizedWeight
                                }
                                }
                                DaixIcon {
                                visible: listRow.hasIcon
                                anchors.centerIn: parent
                                size: DaixToken.dp(24)
                                source: root._isIconUrl(listRow.itemIcon) ? listRow.itemIcon : ""
                                glyph: root._isIconUrl(listRow.itemIcon) ? "" : listRow.itemIcon
                                color: listRow.fgColor
                                reduceMotion: root.reduceMotion
                                }
                                }
                                // Основной текст и вспомогательный текст (без двойного вычитания отступов!)
                                Column {
                                anchors.verticalCenter: parent.verticalCenter
                                width: Math.max(
                                0,
                                contentRow.width
                                - listRow.leadingSlotWidth
                                - listRow.trailingSlotWidth
                                )
                                spacing: DaixToken.dp(2)
                                Text {
                                width: parent.width
                                text: listRow.itemTitle
                                color: listRow.fgColor
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.bodyLarge.pixelSize
                                font.weight: listRow.isSelected
                                ? DaixType.bodyLarge.emphasizedWeight
                                : DaixType.bodyLarge.fontWeight
                                font.letterSpacing: listRow.isSelected
                                ? DaixType.bodyLarge.emphasizedLetterSpacing
                                : DaixType.bodyLarge.letterSpacing
                                elide: Text.ElideRight
                                }
                                Text {
                                visible: listRow.itemSubtitle !== ""
                                width: parent.width
                                text: listRow.itemSubtitle
                                color: listRow.subFgColor
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.bodyMedium.pixelSize
                                font.weight: DaixType.bodyMedium.fontWeight
                                font.letterSpacing: DaixType.bodyMedium.letterSpacing
                                wrapMode: Text.WordWrap
                                maximumLineCount: 2
                                elide: Text.ElideRight
                                }
                                }
                                // Ведомые метаданные и индикатор выбора через DaixIcon
                                Row {
                                id: trailingRow
                                visible: listRow.hasTrailing
                                anchors.verticalCenter: parent.verticalCenter
                                spacing: DaixToken.dp(8)
                                Text {
                                id: metaLabel
                                visible: listRow.itemMeta !== ""
                                anchors.verticalCenter: parent.verticalCenter
                                text: listRow.itemMeta
                                color: listRow.subFgColor
                                font.family: DaixType.bodyFamily
                                font.pixelSize: DaixType.labelSmall.pixelSize
                                font.weight: DaixType.labelSmall.fontWeight
                                font.letterSpacing: DaixType.labelSmall.letterSpacing
                                }
                                DaixIcon {
                                visible: root.showSelectionIndicator && listRow.isSelected
                                anchors.verticalCenter: parent.verticalCenter
                                size: DaixToken.dp(18)
                                glyph: "✓"
                                color: DaixTheme.primary
                                reduceMotion: root.reduceMotion
                                }
                                }
                                }
                                // Разделитель для обычного (не сегментированного) списка
                                Rectangle {
                                visible: !root.segmented && root.showDividers && index < root.count - 1
                                anchors.bottom: parent.bottom
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.leftMargin: listRow.hasLeadingVisual ? DaixToken.dp(56) : DaixToken.dp(16)
                                anchors.rightMargin: DaixToken.dp(16)
                                height: DaixToken.dp(1)
                                color: DaixTheme.outlineVariant
                                }
                                MouseArea {
                                id: rowMouse
                                anchors.fill: parent
                                enabled: !listRow.isDisabled
                                hoverEnabled: true
                                property bool isHovered: false
                                property bool hasKeyboardFocus: false
                                onActiveFocusChanged: {
                                if (!activeFocus) hasKeyboardFocus = false
                                }
                                onEntered: isHovered = true
                                onExited: isHovered = false
                                onCanceled: isHovered = false
                                onPressed: hasKeyboardFocus = false
                                onClicked: {
                                isHovered = false
                                if (root.currentIndex === index && root.allowDeselect) {
                                root.currentIndex = -1
                                } else {
                                root.currentIndex = index
                                }
                                root.selectionChanged(root.currentIndex)
                                root.itemClicked(index, rawItem)
                                }
                                Keys.onReturnPressed: {
                                hasKeyboardFocus = true
                                if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                                clicked(null)
                                }
                                Keys.onSpacePressed: {
                                hasKeyboardFocus = true
                                if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                                clicked(null)
                                }
                                }
                                }
                                }
                                }
                                }
                                }
