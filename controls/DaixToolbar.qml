import QtQuick 2.12
import "../core"

Item {
    id: root

    // Стиль макета ("standard" | "floating"), цветовой стиль M3E ("standard" | "vibrant") и ориентация
    property string variant: "standard"
    property string colorStyle: "standard" // "standard" | "vibrant"
    property int orientation: Qt.Horizontal
    property var model: []
    property bool hidden: false
    property bool compact: false
    property bool showLabels: false
    property bool reduceMotion: DaixMotion.reduceMotion

    // Ключи ролей для элементов модели
    property string labelRole: "label"
    property string iconRole: "icon"
    property string checkedRole: "checked"
    property string checkableRole: "checkable"
    property string disabledRole: "disabled"
    property string dividerRole: "divider"

    // Опциональный слот для кастомных элементов внутри тулбара (например, FAB)
    default property alias content: customSlot.data

    signal itemClicked(int index, var itemData)
    signal itemToggled(int index, bool checked, var itemData)

    readonly property bool isVertical: root.orientation === Qt.Vertical
    readonly property bool isFloating: root.variant === "floating"
    readonly property bool isVibrant: root.colorStyle === "vibrant"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    // Официальные размеры M3 Expressive Toolbar: 64 dp (56 dp compact), 8 dp padding, 4 dp gap
    readonly property int baseBarExtent: root.compact ? DaixToken.dp(56) : DaixToken.dp(64)
    readonly property int minTouchTarget: DaixToken.dp(48)
    readonly property int itemSpacing: DaixToken.dp(4)
    readonly property int outerPadding: DaixToken.dp(8)

    property var checkedStates: []

    onModelChanged: _syncCheckedStates()
    Component.onCompleted: _syncCheckedStates()

    function _syncCheckedStates() {
        var next = []
        for (var i = 0; i < count; i++) {
            var it = _itemAt(i)
            next.push(Boolean(_roleValue(it, root.checkedRole, false)))
        }
        checkedStates = next
    }

    // Пружинный показ/скрытие тулбара (hidden: false <-> true)
    property real rawReveal: root.hidden ? 0.0 : 1.0
    property real fromReveal: rawReveal
    readonly property real springReveal: DaixMotion.springProgress(rawReveal, DaixMotion.active.spatialDefault)
    readonly property real revealFactor: root.reduceMotion
        ? (root.hidden ? 0.0 : 1.0)
        : (fromReveal + ((root.hidden ? 0.0 : 1.0) - fromReveal) * springReveal)

    onHiddenChanged: {
        if (root.reduceMotion) {
            fromReveal = root.hidden ? 0.0 : 1.0
            rawReveal = root.hidden ? 0.0 : 1.0
            return
        }
        fromReveal = revealFactor
        revealAnim.stop()
        rawReveal = 0.0
        revealAnim.start()
    }

    NumberAnimation {
        id: revealAnim
        target: root
        property: "rawReveal"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialDefault)
        easing.type: Easing.Linear
        onStopped: root.fromReveal = root.hidden ? 0.0 : 1.0
    }

    readonly property real computedExtent: Math.max(root.minTouchTarget, root.baseBarExtent)

    implicitWidth: root.isVertical
        ? Math.max(0, Math.round(computedExtent * revealFactor))
        : Math.max(DaixToken.dp(120), mainFlowOrBox.implicitWidth + outerPadding * 2)
    implicitHeight: root.isVertical
        ? Math.max(DaixToken.dp(120), mainFlowOrBox.implicitHeight + outerPadding * 2)
        : Math.max(0, Math.round(computedExtent * revealFactor))

    visible: revealFactor > 0.005 || !root.hidden

    transform: Translate {
        x: root.isVertical
            ? (root.isRtl ? 1 : -1) * (root.computedExtent + DaixToken.dp(8)) * (1.0 - Math.max(0.0, Math.min(1.06, root.revealFactor)))
            : 0
        y: root.isVertical
            ? 0
            : (root.computedExtent + DaixToken.dp(8)) * (1.0 - Math.max(0.0, Math.min(1.06, root.revealFactor)))
    }

    // Цветовые роли M3 Expressive Toolbar ("standard" vs "vibrant")
    readonly property color containerColor: {
        if (root.isVibrant) return DaixTheme.primaryContainer
        if (root.isFloating) return DaixTheme.surfaceContainerHigh
        return DaixTheme.surfaceContainer
    }

    readonly property color defaultItemFg: root.isVibrant
        ? DaixTheme.onPrimaryContainer
        : DaixTheme.onSurfaceVariant

    readonly property color checkedItemBg: root.isVibrant
        ? DaixTheme.primary
        : DaixTheme.secondaryContainer

    readonly property color checkedItemFg: root.isVibrant
        ? DaixTheme.onPrimary
        : DaixTheme.onSecondaryContainer

    readonly property color dividerColor: root.isVibrant
        ? Qt.rgba(DaixTheme.onPrimaryContainer.r, DaixTheme.onPrimaryContainer.g, DaixTheme.onPrimaryContainer.b, 0.24)
        : DaixTheme.outlineVariant

    readonly property real containerRadius: {
        if (!root.isFloating) return 0
        if (root.isVertical) return width * 0.5
        return height * 0.5
    }

    function _itemAt(idx) {
        if (!model || idx < 0 || idx >= count) return null
        if (typeof model.get === "function") return model.get(idx)
        return model[idx]
    }

    function _roleValue(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") {
            return role === root.iconRole ? item : fallback
        }
        if (item[role] !== undefined) return item[role]
        if (role === "icon" && item.leadingIcon !== undefined) return item.leadingIcon
        if (role === "label" && item.title !== undefined) return item.title
        if (role === "divider" && item.type === "divider") return true
        return fallback
    }

    function _isDivider(item) { return Boolean(_roleValue(item, root.dividerRole, false)) }
    function _isItemDisabled(item) { return Boolean(_roleValue(item, root.disabledRole, false)) }
    function _isItemCheckable(item) { return Boolean(_roleValue(item, root.checkableRole, false)) }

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
            if (!_isDivider(it) && !_isItemDisabled(it)) return candidate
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
    }

    // Elevation-тень для Floating Toolbar
    Repeater {
        model: (root.isFloating && !root.hidden) ? 3 : 0
        Rectangle {
            readonly property real spread: DaixToken.dp((index + 1) * 1.5)
            readonly property real yOffset: DaixToken.dp(index + 1)
            x: -spread * 0.5
            y: yOffset
            width: root.width + spread
            height: root.height + spread * 0.4
            radius: root.containerRadius + spread * 0.5
            color: DaixTheme.shadow
            opacity: (DaixTheme.darkMode ? 0.14 : 0.08) / (index + 1)
        }
    }

    // Контейнер тулбара
    Rectangle {
        id: barSurface
        anchors.fill: parent
        radius: root.containerRadius
        color: root.containerColor
    }

    // Разделитель для стандартного docked тулбара
    Rectangle {
        visible: !root.isFloating && !root.isVertical && !root.isVibrant
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: DaixToken.dp(1)
        color: DaixTheme.outlineVariant
    }

    Rectangle {
        visible: !root.isFloating && root.isVertical && !root.isVibrant
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        x: root.isRtl ? 0 : (parent.width - width)
        width: DaixToken.dp(1)
        color: DaixTheme.outlineVariant
    }

    Item {
        id: mainFlowOrBox
        anchors.centerIn: parent
        implicitWidth: root.isVertical
            ? Math.max(root.minTouchTarget, itemsColumn.implicitWidth)
            : (itemsRow.implicitWidth + (customSlot.children.length > 0 ? customSlot.implicitWidth + root.itemSpacing : 0))
            implicitHeight: root.isVertical
            ? (itemsColumn.implicitHeight + (customSlot.children.length > 0 ? customSlot.implicitHeight + root.itemSpacing : 0))
            : Math.max(root.minTouchTarget, itemsRow.implicitHeight)
            Row {
            id: itemsRow
            visible: !root.isVertical
            anchors.verticalCenter: parent.verticalCenter
            spacing: root.itemSpacing
            layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
            Repeater {
            id: hRepeater
            model: root.count
            delegate: Loader {
            readonly property int itemIdx: index
            readonly property var rawItem: root._itemAt(index)
            readonly property bool dividerFlag: root._isDivider(rawItem)
            sourceComponent: dividerFlag ? vDividerComp : hButtonComp
            }
            }
            }
            Column {
            id: itemsColumn
            visible: root.isVertical
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: root.itemSpacing
            Repeater {
            id: vRepeater
            model: root.count
            delegate: Loader {
            readonly property int itemIdx: index
            readonly property var rawItem: root._itemAt(index)
            readonly property bool dividerFlag: root._isDivider(rawItem)
            sourceComponent: dividerFlag ? hDividerComp : vButtonComp
            }
            }
            }
            Item {
            id: customSlot
            visible: children.length > 0
            x: root.isVertical ? (parent.width - width) * 0.5 : (itemsRow.width + root.itemSpacing)
            y: root.isVertical ? (itemsColumn.height + root.itemSpacing) : (parent.height - height) * 0.5
            width: childrenRect.width
            height: childrenRect.height
            }
            }
            Component {
            id: vDividerComp
            Item {
            width: DaixToken.dp(12)
            height: root.minTouchTarget
            Rectangle {
            anchors.centerIn: parent
            width: DaixToken.dp(1)
            height: DaixToken.dp(24)
            color: root.dividerColor
            }
            }
            }
            Component {
            id: hDividerComp
            Item {
            width: root.minTouchTarget
            height: DaixToken.dp(12)
            Rectangle {
            anchors.centerIn: parent
            width: DaixToken.dp(24)
            height: DaixToken.dp(1)
            color: root.dividerColor
            }
            }
            }
            // Горизонтальная кнопка M3E Toolbar: каноничный морфинг 20 dp (pill) <-> 12 dp (rounded square) через spatialFast
            Component {
            id: hButtonComp
            Item {
            id: hBtnRoot
            readonly property int idx: itemIdx
            readonly property var dataObj: rawItem
            readonly property string btnLabel: String(root._roleValue(dataObj, root.labelRole, ""))
            readonly property string btnIcon: String(root._roleValue(dataObj, root.iconRole, ""))
            readonly property bool isDisabled: root._isItemDisabled(dataObj)
            readonly property bool isChecked: root._isItemChecked(idx, dataObj)
            readonly property bool showText: root.showLabels && btnLabel !== ""
            readonly property bool isPressed: hMouse.pressed && !isDisabled
            function focusBtn() {
            hMouse.hasKeyboardFocus = true
            hMouse.forceActiveFocus(Qt.TabFocusReason)
            }
            // Каноничный M3E Shape Morph без завала радиуса за пределы halfHeight
            readonly property real halfH: DaixToken.dp(20)
            readonly property real targetR: isPressed
            ? DaixToken.dp(8)
            : (isChecked ? DaixToken.radiusMd : halfH)
            property real rawMorph: 1.0
            property real fromR: targetR
            property real toR: targetR
            readonly property real springMorph: DaixMotion.springProgress(rawMorph, DaixMotion.active.spatialFast)
            readonly property real currentR: Math.max(
            DaixToken.dp(6),
            Math.min(halfH, fromR + (toR - fromR) * springMorph)
            )
            onTargetRChanged: {
            if (root.reduceMotion || isDisabled) {
            morphAnimH.stop()
            fromR = targetR
            toR = targetR
            rawMorph = 1.0
            return
            }
            fromR = currentR
            toR = targetR
            morphAnimH.stop()
            rawMorph = 0.0
            morphAnimH.start()
            }
            NumberAnimation {
            id: morphAnimH
            target: hBtnRoot
            property: "rawMorph"
            from: 0.0
            to: 1.0
            duration: DaixMotion.duration(DaixMotion.active.spatialFast)
            easing.type: Easing.Linear
            onStopped: hBtnRoot.fromR = hBtnRoot.toR
            }
            width: Math.max(
            root.minTouchTarget,
            showText ? (hInnerRow.implicitWidth + DaixToken.dp(24)) : root.minTouchTarget
            )
            height: root.minTouchTarget
            opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0
            readonly property color fgColor: isChecked ? root.checkedItemFg : root.defaultItemFg
            Rectangle {
            visible: hMouse.activeFocus && hMouse.hasKeyboardFocus && !isPressed && !isDisabled
            x: hPill.x - DaixToken.dp(4)
            y: hPill.y - DaixToken.dp(4)
            width: hPill.width + DaixToken.dp(8)
            height: hPill.height + DaixToken.dp(8)
            radius: hBtnRoot.currentR + DaixToken.dp(4)
            color: "transparent"
            border.width: DaixToken.dp(3)
            border.color: DaixTheme.secondary
            }
            Rectangle {
            id: hPill
            anchors.centerIn: parent
            width: showText ? (parent.width - DaixToken.dp(4)) : DaixToken.dp(40)
            height: DaixToken.dp(40)
            radius: hBtnRoot.currentR
            color: isChecked ? root.checkedItemBg : "transparent"
            Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
            duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
            easing.type: DaixMotion.active.effectsFast.easingType
            }
            }
            Rectangle {
            anchors.fill: parent
            radius: hBtnRoot.currentR
            color: hBtnRoot.fgColor
            opacity: {
            if (isDisabled) return 0.0
            if (isPressed) return DaixToken.pressedOpacity
            if (hMouse.isHovered) return DaixToken.hoverOpacity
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
            id: hInnerRow
            anchors.centerIn: parent
            spacing: (btnIcon !== "" && showText) ? DaixToken.dp(8) : 0
            layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
            DaixIcon {
            visible: btnIcon !== ""
            anchors.verticalCenter: parent.verticalCenter
            size: DaixToken.dp(24)
            source: root._isIconUrl(btnIcon) ? btnIcon : ""
            glyph: root._isIconUrl(btnIcon) ? "" : btnIcon
            color: hBtnRoot.fgColor
            reduceMotion: root.reduceMotion
            }
            Text {
            visible: showText
            anchors.verticalCenter: parent.verticalCenter
            text: btnLabel
            color: hBtnRoot.fgColor
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.labelLarge.pixelSize
            font.weight: isChecked
            ? DaixType.labelLarge.emphasizedWeight
            : DaixType.labelLarge.fontWeight
            font.letterSpacing: isChecked
            ? DaixType.labelLarge.emphasizedLetterSpacing
            : DaixType.labelLarge.letterSpacing
            elide: Text.ElideRight
            }
            }
            }
            MouseArea {
            id: hMouse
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
            Keys.onLeftPressed: {
            var step = root.isRtl ? 1 : -1
            var nIdx = root._findNextInteractiveIndex(idx, step)
            if (nIdx >= 0) {
            var ldr = hRepeater.itemAt(nIdx)
            if (ldr && ldr.item && ldr.item.focusBtn) ldr.item.focusBtn()
            }
            }
            Keys.onRightPressed: {
            var step = root.isRtl ? -1 : 1
            var nIdx = root._findNextInteractiveIndex(idx, step)
            if (nIdx >= 0) {
            var ldr = hRepeater.itemAt(nIdx)
            if (ldr && ldr.item && ldr.item.focusBtn) ldr.item.focusBtn()
            }
            }
            Keys.onReturnPressed: {
            hBtnRoot.focusBtn()
            root._activateItem(idx)
            }
            Keys.onSpacePressed: {
            hBtnRoot.focusBtn()
            root._activateItem(idx)
            }
            onClicked: {
            isHovered = false
            root._activateItem(idx)
            }
            }
            }
            }
            // Вертикальная кнопка M3E Toolbar
            Component {
            id: vButtonComp
            Item {
            id: vBtnRoot
            readonly property int idx: itemIdx
            readonly property var dataObj: rawItem
            readonly property string btnLabel: String(root._roleValue(dataObj, root.labelRole, ""))
            readonly property string btnIcon: String(root._roleValue(dataObj, root.iconRole, ""))
            readonly property bool isDisabled: root._isItemDisabled(dataObj)
            readonly property bool isChecked: root._isItemChecked(idx, dataObj)
            readonly property bool showText: root.showLabels && btnLabel !== ""
            readonly property bool isPressed: vMouse.pressed && !isDisabled
            function focusBtn() {
            vMouse.hasKeyboardFocus = true
            vMouse.forceActiveFocus(Qt.TabFocusReason)
            }
            readonly property real halfW: DaixToken.dp(20)
            readonly property real targetR: isPressed
            ? DaixToken.dp(8)
            : (isChecked ? DaixToken.radiusMd : halfW)
            property real rawMorph: 1.0
            property real fromR: targetR
            property real toR: targetR
            readonly property real springMorph: DaixMotion.springProgress(rawMorph, DaixMotion.active.spatialFast)
            readonly property real currentR: Math.max(
            DaixToken.dp(6),
            Math.min(halfW, fromR + (toR - fromR) * springMorph)
            )
            onTargetRChanged: {
            if (root.reduceMotion || isDisabled) {
            morphAnimV.stop()
            fromR = targetR
            toR = targetR
            rawMorph = 1.0
            return
            }
            fromR = currentR
            toR = targetR
            morphAnimV.stop()
            rawMorph = 0.0
            morphAnimV.start()
            }
            NumberAnimation {
            id: morphAnimV
            target: vBtnRoot
            property: "rawMorph"
            from: 0.0
            to: 1.0
            duration: DaixMotion.duration(DaixMotion.active.spatialFast)
            easing.type: Easing.Linear
            onStopped: vBtnRoot.fromR = vBtnRoot.toR
            }
            width: Math.max(root.minTouchTarget, root.computedExtent - DaixToken.dp(12))
            height: showText ? Math.max(root.minTouchTarget, DaixToken.dp(56)) : root.minTouchTarget
            opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0
            readonly property color fgColor: isChecked ? root.checkedItemFg : root.defaultItemFg
            Rectangle {
            visible: vMouse.activeFocus && vMouse.hasKeyboardFocus && !isPressed && !isDisabled
            x: vPill.x - DaixToken.dp(4)
            y: vPill.y - DaixToken.dp(4)
            width: vPill.width + DaixToken.dp(8)
            height: vPill.height + DaixToken.dp(8)
            radius: vBtnRoot.currentR + DaixToken.dp(4)
            color: "transparent"
            border.width: DaixToken.dp(3)
            border.color: DaixTheme.secondary
            }
            Rectangle {
            id: vPill
            anchors.centerIn: parent
            width: DaixToken.dp(40)
            height: showText ? (parent.height - DaixToken.dp(4)) : DaixToken.dp(40)
            radius: vBtnRoot.currentR
            color: isChecked ? root.checkedItemBg : "transparent"
            Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
            duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
            easing.type: DaixMotion.active.effectsFast.easingType
            }
            }
            Rectangle {
            anchors.fill: parent
            radius: vBtnRoot.currentR
            color: vBtnRoot.fgColor
            opacity: {
            if (isDisabled) return 0.0
            if (isPressed) return DaixToken.pressedOpacity
            if (vMouse.isHovered) return DaixToken.hoverOpacity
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
            Column {
            anchors.centerIn: parent
            spacing: DaixToken.dp(2)
            DaixIcon {
            visible: btnIcon !== ""
            anchors.horizontalCenter: parent.horizontalCenter
            size: DaixToken.dp(24)
            source: root._isIconUrl(btnIcon) ? btnIcon : ""
            glyph: root._isIconUrl(btnIcon) ? "" : btnIcon
            color: vBtnRoot.fgColor
            reduceMotion: root.reduceMotion
            }
            Text {
            visible: showText
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: btnLabel
            color: vBtnRoot.fgColor
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.labelSmall.pixelSize
            font.weight: isChecked
            ? DaixType.labelSmall.emphasizedWeight
            : DaixType.labelSmall.fontWeight
            elide: Text.ElideRight
            }
            }
            }
            MouseArea {
            id: vMouse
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
            Keys.onUpPressed: {
            var nIdx = root._findNextInteractiveIndex(idx, -1)
            if (nIdx >= 0) {
            var ldr = vRepeater.itemAt(nIdx)
            if (ldr && ldr.item && ldr.item.focusBtn) ldr.item.focusBtn()
            }
            }
            Keys.onDownPressed: {
            var nIdx = root._findNextInteractiveIndex(idx, 1)
            if (nIdx >= 0) {
            var ldr = vRepeater.itemAt(nIdx)
            if (ldr && ldr.item && ldr.item.focusBtn) ldr.item.focusBtn()
            }
            }
            Keys.onReturnPressed: {
            vBtnRoot.focusBtn()
            root._activateItem(idx)
            }
            Keys.onSpacePressed: {
            vBtnRoot.focusBtn()
            root._activateItem(idx)
            }
            onClicked: {
            isHovered = false
            root._activateItem(idx)
            }
            }
            }
            }
            }
