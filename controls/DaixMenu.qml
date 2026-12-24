import QtQuick 2.12
import "../core"

Item {
    id: root

    // Вариант оформления: "expressive" (новый M3E Android 16) | "basic" (классический M3)
    property string variant: "expressive"
    property bool open: false
    property var model: []
    property int minMenuWidth: DaixToken.dp(180)
    property int maxMenuWidth: DaixToken.dp(280)
    property int maxMenuHeight: DaixToken.dp(340)
    property bool closeOnSelect: true
    property bool reduceMotion: DaixMotion.reduceMotion

    // Ключи ролей для JS-объектов, ListModel или QAbstractListModel
    property string labelRole: "label"
    property string leadingIconRole: "leadingIcon"
    property string trailingTextRole: "trailingText"
    property string trailingIconRole: "trailingIcon"
    property string checkedRole: "checked"
    property string checkableRole: "checkable"
    property string destructiveRole: "destructive"
    property string disabledRole: "disabled"
    property string dividerRole: "divider"

    signal itemClicked(int index, var itemData)
    signal itemToggled(int index, bool checked, var itemData)
    signal opened()
    signal closed()

    readonly property bool isExpressive: root.variant === "expressive"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property real menuRadius: root.isExpressive ? DaixToken.radiusLg : DaixToken.radiusSm
    readonly property int sideInset: root.isExpressive ? DaixToken.dp(6) : 0
    readonly property int rowGap: root.isExpressive ? DaixToken.dp(2) : 0

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    property var checkedStates: []

    onModelChanged: _syncCheckedStates()

    function _syncCheckedStates() {
        var next = []
        for (var i = 0; i < count; i++) {
            var it = _itemAt(i)
            next.push(Boolean(_roleValue(it, root.checkedRole, false)))
        }
        checkedStates = next
    }

    // Пружинный прогресс открытия / закрытия меню (M3E spatial)
    property real rawOpen: root.open ? 1.0 : 0.0
    property real fromOpen: rawOpen
    readonly property real springOpen: DaixMotion.springProgress(
        rawOpen,
        DaixMotion.active.spatialFast
    )
    readonly property real openFactor: root.reduceMotion
        ? (root.open ? 1.0 : 0.0)
        : (fromOpen + ((root.open ? 1.0 : 0.0) - fromOpen) * springOpen)

    onOpenChanged: {
        if (root.open) {
            _syncCheckedStates()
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
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.Linear
        onStopped: {
            root.fromOpen = root.open ? 1.0 : 0.0
        }
    }

    readonly property int computedWidth: {
        var w = root.minMenuWidth
        for (var i = 0; i < count; i++) {
            var it = _itemAt(i)
            if (_isDivider(it)) continue
            var lbl = String(_roleValue(it, root.labelRole, ""))
            var trText = String(_roleValue(it, root.trailingTextRole, ""))
            var hasLead = String(_roleValue(it, root.leadingIconRole, "")) !== "" || _isItemCheckable(it)
            var hasTrail = trText !== "" || String(_roleValue(it, root.trailingIconRole, "")) !== ""
            var est = DaixToken.dp(24) + root.sideInset * 2
                + lbl.length * DaixToken.dp(8)
                + trText.length * DaixToken.dp(7)
                + (hasLead ? DaixToken.dp(36) : 0)
                + (hasTrail ? DaixToken.dp(36) : 0)
            if (est > w) w = est
        }
        return Math.max(root.minMenuWidth, Math.min(root.maxMenuWidth, w))
    }

    readonly property int computedHeight: {
        var rawH = menuColumn.implicitHeight + DaixToken.dp(16)
        return Math.max(DaixToken.dp(48), Math.min(root.maxMenuHeight, rawH))
    }

    readonly property real clampedOpenFactor: Math.max(0.0, Math.min(1.08, root.openFactor))

    implicitWidth: root.computedWidth
    implicitHeight: Math.max(0, root.computedHeight * clampedOpenFactor)
    width: computedWidth
    height: computedHeight
    visible: openFactor > 0.005 || root.open

    function _itemAt(idx) {
        if (!model || idx < 0 || idx >= count) return null
        if (typeof model.get === "function") return model.get(idx)
        return model[idx]
    }

    function _roleValue(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") {
            return role === root.labelRole ? item : fallback
        }
        if (item[role] !== undefined) return item[role]
        if (role === "label") {
            if (item.title !== undefined) return item.title
            if (item.text !== undefined) return item.text
        }
        if (role === "leadingIcon" && item.icon !== undefined) return item.icon
        if (role === "trailingText" && item.shortcut !== undefined) return item.shortcut
        if (role === "divider" && item.type === "divider") return true
        return fallback
    }

    function _isDivider(item) {
        return Boolean(_roleValue(item, root.dividerRole, false))
    }

    function _isItemDisabled(item) {
        return Boolean(_roleValue(item, root.disabledRole, false))
    }

    function _isItemDestructive(item) {
        return Boolean(_roleValue(item, root.destructiveRole, false))
    }

    function _isItemCheckable(item) {
        return Boolean(_roleValue(item, root.checkableRole, false))
    }

    function _isItemChecked(idx, item) {
        if (root.checkedStates && idx >= 0 && idx < root.checkedStates.length) {
            return Boolean(root.checkedStates[idx])
        }
        return Boolean(_roleValue(item, root.checkedRole, false))
    }

    function _setItemChecked(idx, val) {
        var next = []
        for (var i = 0; i < root.count; i++) {
            var prevVal = (root.checkedStates && i < root.checkedStates.length)
                ? Boolean(root.checkedStates[i])
                : Boolean(_roleValue(_itemAt(i), root.checkedRole, false))
            next.push(i === idx ? Boolean(val) : prevVal)
        }
        root.checkedStates = next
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

    function _findNextInteractiveIndex(startIdx, step) {
        if (root.count <= 0) return -1
        for (var offset = 1; offset <= root.count; offset++) {
            var candidate = (startIdx + step * offset + root.count * 4) % root.count
            var it = _itemAt(candidate)
            if (!_isDivider(it) && !_isItemDisabled(it)) {
                return candidate
            }
        }
        return -1
    }

    function _activateItem(idx) {
        var it = _itemAt(idx)
        if (!it || _isDivider(it) || _isItemDisabled(it)) return
        if (_isItemCheckable(it)) {
            var nextChecked = !_isItemChecked(idx, it)
            _setItemChecked(idx, nextChecked)
            root.itemToggled(idx, nextChecked, it)
        }
        root.itemClicked(idx, it)
        if (root.closeOnSelect) {
            root.open = false
        }
    }

    function focusFirstItem() {
        var first = _findNextInteractiveIndex(-1, 1)
        if (first >= 0) {
            var ldr = menuRepeater.itemAt(first)
            if (ldr && ldr.item && ldr.item.focusEntry) ldr.item.focusEntry()
        }
    }

    // Мягкая 3-слойная elevation-тень меню (60 FPS без шейдеров)
    Repeater {
        model: (!root.open && root.openFactor <= 0.05) ? 0 : 3
        Rectangle {
            readonly property real spread: DaixToken.dp((index + 1) * 1.5)
            readonly property real yOffset: DaixToken.dp((index + 1) * 1.2)
            x: -spread * 0.5
            y: yOffset
            width: root.width + spread
            height: root.computedHeight + spread * 0.4
            radius: root.menuRadius + spread * 0.5
            color: DaixTheme.shadow
            opacity: {
                var base = DaixTheme.darkMode ? 0.14 : 0.08
                return (base * Math.max(0.0, Math.min(1.0, root.openFactor))) / (index + 1)
            }
            transform: Scale {
                origin.x: root.isRtl ? width : 0
                origin.y: 0
                xScale: 0.92 + 0.08 * root.clampedOpenFactor
                yScale: 0.85 + 0.15 * root.clampedOpenFactor
            }
        }
    }

    // Основная поверхность меню
    Rectangle {
        id: menuSurface
        width: parent.width
        height: root.computedHeight
        radius: root.menuRadius
        color: DaixTheme.darkMode ? DaixTheme.surfaceContainerHigh : DaixTheme.surfaceContainer
        border.width: DaixToken.dp(1)
        border.color: DaixTheme.outlineVariant
        opacity: Math.max(0.0, Math.min(1.0, root.openFactor))
        transform: Scale {
            origin.x: root.isRtl ? menuSurface.width : 0
            origin.y: 0
            xScale: 0.92 + 0.08 * root.clampedOpenFactor
            yScale: 0.85 + 0.15 * root.clampedOpenFactor
            }
            Flickable {
            anchors.fill: parent
            anchors.topMargin: DaixToken.dp(8)
            anchors.bottomMargin: DaixToken.dp(8)
            contentWidth: width
            contentHeight: menuColumn.implicitHeight
            clip: true
            Column {
            id: menuColumn
            width: parent.width
            spacing: root.rowGap
            Repeater {
            id: menuRepeater
            model: root.count
            delegate: Loader {
            readonly property int entryIdx: index
            readonly property var rawEntry: root._itemAt(index)
            readonly property bool dividerEntry: root._isDivider(rawEntry)
            sourceComponent: dividerEntry ? menuDividerComp : menuEntryComp
            }
            }
            }
            }
            }
            Component {
            id: menuDividerComp
            Item {
            width: menuColumn.width
            height: DaixToken.dp(9)
            Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: root.isExpressive ? DaixToken.dp(12) : 0
            anchors.rightMargin: root.isExpressive ? DaixToken.dp(12) : 0
            height: DaixToken.dp(1)
            color: DaixTheme.outlineVariant
            }
            }
            }
            Component {
            id: menuEntryComp
            Item {
            id: entryItem
            readonly property int idx: entryIdx
            readonly property var entryObj: rawEntry
            readonly property string itemLabel: String(root._roleValue(entryObj, root.labelRole, ""))
            readonly property string leadIcon: String(root._roleValue(entryObj, root.leadingIconRole, ""))
            readonly property string trailText: String(root._roleValue(entryObj, root.trailingTextRole, ""))
            readonly property string trailIcon: String(root._roleValue(entryObj, root.trailingIconRole, ""))
            readonly property bool isDisabled: root._isItemDisabled(entryObj)
            readonly property bool isDestructive: root._isItemDestructive(entryObj)
            readonly property bool isCheckable: root._isItemCheckable(entryObj)
            readonly property bool isChecked: root._isItemChecked(idx, entryObj)
            function focusEntry() {
            entryMouse.hasKeyboardFocus = true
            entryMouse.forceActiveFocus(Qt.TabFocusReason)
            }
            readonly property string effectiveLeadIcon: {
            if (isCheckable && isChecked) return "✓"
            return leadIcon
            }
            readonly property bool showLeadSlot: effectiveLeadIcon !== "" || isCheckable
            readonly property bool showTrailSlot: trailText !== "" || trailIcon !== ""
            width: menuColumn.width
            height: DaixToken.dp(48)
            opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0
            readonly property color textColor: {
            if (isDestructive) return DaixTheme.error
            if (isChecked) return DaixTheme.onSecondaryContainer
            return DaixTheme.onSurface
            }
            readonly property color subTextColor: {
            if (isDestructive) return DaixTheme.error
            if (isChecked) return DaixTheme.onSecondaryContainer
            return DaixTheme.onSurfaceVariant
            }
            // В expressive-режиме пункты имеют скруглённую капсулу с морфингом в пилюлю при выборе/нажатии
            readonly property real itemRowRadius: {
            if (!root.isExpressive) return 0
            if (isChecked || entryMouse.pressed) return (height * 0.5)
            return DaixToken.radiusMd
            }
            property real animRowRadius: itemRowRadius
            Behavior on animRowRadius {
            enabled: !root.reduceMotion && root.isExpressive
            SpringAnimation {
            spring: 4.8
            damping: 0.42
            epsilon: 0.25
            }
            }
            // Фокус-ринг (только при навигации с клавиатуры)
            Rectangle {
            visible: entryMouse.activeFocus && entryMouse.hasKeyboardFocus && !entryMouse.pressed && !isDisabled
            x: root.sideInset + DaixToken.dp(2)
            y: DaixToken.dp(2)
            width: Math.max(0, parent.width - (root.sideInset + DaixToken.dp(2)) * 2)
            height: Math.max(0, parent.height - DaixToken.dp(4))
            radius: root.isExpressive ? entryItem.animRowRadius : DaixToken.radiusSm
            color: "transparent"
            border.width: DaixToken.dp(3)
            border.color: DaixTheme.secondary
            z: 2
            }
            // Подложка выбранного пункта (checked)
            Rectangle {
            visible: isChecked
            x: root.sideInset
            y: 0
            width: Math.max(0, parent.width - root.sideInset * 2)
            height: parent.height
            radius: entryItem.animRowRadius
            color: DaixTheme.secondaryContainer
            }
            // State layer (hover / pressed) в форме плашки
            Rectangle {
            x: root.sideInset
            y: 0
            width: Math.max(0, parent.width - root.sideInset * 2)
            height: parent.height
            radius: entryItem.animRowRadius
            color: textColor
            opacity: {
            if (isDisabled) return 0.0
            if (entryMouse.pressed) return DaixToken.pressedOpacity
            if (entryMouse.isHovered) return DaixToken.hoverOpacity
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
            anchors.verticalCenter: parent.verticalCenter
            x: root.sideInset + DaixToken.dp(12)
            width: Math.max(0, parent.width - (root.sideInset + DaixToken.dp(12)) * 2)
            spacing: DaixToken.dp(12)
            layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
            // Ведущая иконка / маркер выбора (20 dp)
            Item {
            visible: showLeadSlot
            width: DaixToken.dp(20)
            height: DaixToken.dp(20)
            anchors.verticalCenter: parent.verticalCenter
            DaixIcon {
            visible: effectiveLeadIcon !== ""
            anchors.centerIn: parent
            size: DaixToken.dp(20)
            source: root._isIconUrl(effectiveLeadIcon) ? effectiveLeadIcon : ""
            glyph: root._isIconUrl(effectiveLeadIcon) ? "" : effectiveLeadIcon
            color: subTextColor
            reduceMotion: root.reduceMotion
            }
            }
            // Основной текст пункта
            Text {
            visible: itemLabel !== ""
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(
            0,
            parent.width
            - (showLeadSlot ? DaixToken.dp(32) : 0)
            - (showTrailSlot ? (trailSlotRow.implicitWidth + DaixToken.dp(12)) : 0)
            )
            horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
            text: itemLabel
            color: textColor
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.bodyLarge.pixelSize
            font.weight: isChecked
            ? DaixType.bodyLarge.emphasizedWeight
            : DaixType.bodyLarge.fontWeight
            font.letterSpacing: isChecked
            ? DaixType.bodyLarge.emphasizedLetterSpacing
            : DaixType.bodyLarge.letterSpacing
            elide: Text.ElideRight
            }
            // Ведомый текст / иконка
            Row {
            id: trailSlotRow
            visible: showTrailSlot
            anchors.verticalCenter: parent.verticalCenter
            spacing: DaixToken.dp(8)
            layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
            Text {
            visible: trailText !== ""
            anchors.verticalCenter: parent.verticalCenter
            text: trailText
            color: subTextColor
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.labelLarge.pixelSize
            font.weight: DaixType.labelLarge.fontWeight
            font.letterSpacing: DaixType.labelLarge.letterSpacing
            }
            DaixIcon {
            visible: trailIcon !== ""
            anchors.verticalCenter: parent.verticalCenter
            size: DaixToken.dp(20)
            source: root._isIconUrl(trailIcon) ? trailIcon : ""
            glyph: root._isIconUrl(trailIcon) ? "" : trailIcon
            color: subTextColor
            reduceMotion: root.reduceMotion
            }
            }
            }
            MouseArea {
            id: entryMouse
            anchors.fill: parent
            enabled: !isDisabled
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
            Keys.onUpPressed: {
            var nIdx = root._findNextInteractiveIndex(idx, -1)
            if (nIdx >= 0) {
            var ldr = menuRepeater.itemAt(nIdx)
            if (ldr && ldr.item && ldr.item.focusEntry) ldr.item.focusEntry()
            }
            }
            Keys.onDownPressed: {
            var nIdx = root._findNextInteractiveIndex(idx, 1)
            if (nIdx >= 0) {
            var ldr = menuRepeater.itemAt(nIdx)
            if (ldr && ldr.item && ldr.item.focusEntry) ldr.item.focusEntry()
            }
            }
            Keys.onEscapePressed: {
            root.open = false
            }
            Keys.onReturnPressed: {
            entryItem.focusEntry()
            root._activateItem(idx)
            }
            Keys.onSpacePressed: {
            entryItem.focusEntry()
            root._activateItem(idx)
            }
            onClicked: {
            isHovered = false
            root._activateItem(idx)
            }
            }
            }
            }
            }//DaixMenu
