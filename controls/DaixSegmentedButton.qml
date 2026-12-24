import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    // Данные, режимы выбора (single / multiSelect) и настройка M3 / M3E
    property var model: []
    property int currentIndex: 0
    property var selectedIndices: []
    property bool multiSelect: false
    property bool showCheckmark: true
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    property int outerRadius: Math.round(containerHeight * 0.5)
    property int innerRadius: 0

    property string labelRole: "label"
    property string iconRole: "icon"
    property string disabledRole: "disabled"

    signal segmentClicked(int index, var itemData)
    signal selectionChanged(int index)
    signal currentIndexChangedByUser(int index, var itemData)
    signal selectedIndicesChangedByUser(var indices)

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int containerHeight: DaixToken.dp(40)
    readonly property int minTouchHeight: DaixToken.dp(48)

    implicitWidth: Math.max(DaixToken.dp(120), count * DaixToken.dp(96))
    implicitHeight: minTouchHeight
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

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
            if (item.text !== undefined) return item.text
            if (item.title !== undefined) return item.title
        }
        if (role === "icon" && item.glyph !== undefined) return item.glyph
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

    function _isDisabled(idx) {
        if (root.disabled) return true
        return Boolean(_roleValue(_itemAt(idx), root.disabledRole, false))
    }

    function isIndexSelected(idx) {
        if (idx < 0 || idx >= count) return false
        if (!root.multiSelect) return root.currentIndex === idx
        if (!root.selectedIndices) return false
        for (var i = 0; i < root.selectedIndices.length; i++) {
            if (root.selectedIndices[i] === idx) return true
        }
        return false
    }

    function _clearFocusAll() {
        for (var i = 0; i < segRepeater.count; i++) {
            var it = segRepeater.itemAt(i)
            if (it) it.clearSlotFocus()
        }
    }

    function _toggleIndex(idx) {
        if (idx < 0 || idx >= count || _isDisabled(idx)) return
        var data = _itemAt(idx)

        if (!root.multiSelect) {
            if (root.currentIndex !== idx) {
                root.currentIndex = idx
                root.selectionChanged(idx)
                root.currentIndexChangedByUser(idx, data)
            }
            root.segmentClicked(idx, data)
            return
        }

        var next = []
        var found = false
        var src = root.selectedIndices || []
        for (var i = 0; i < src.length; i++) {
            if (src[i] === idx) {
                found = true
            } else {
                next.push(src[i])
            }
        }
        if (!found) next.push(idx)
        next.sort(function(a, b) { return a - b })
        root.selectedIndices = next
        root.selectedIndicesChangedByUser(next)
        root.segmentClicked(idx, data)
    }

    function _findNextEnabled(startIdx, step) {
        if (root.count <= 0) return -1
        for (var offset = 1; offset <= root.count; offset++) {
            var candidate = (startIdx + step * offset + root.count * 4) % root.count
            if (!_isDisabled(candidate)) return candidate
        }
        return -1
    }

    Row {
        id: segmentsRow
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        height: root.minTouchHeight
        spacing: 0
        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            id: segRepeater
            model: root.count

            delegate: Item {
                id: segSlot

                readonly property var itemData: root._itemAt(index)
                readonly property string itemLabel: String(root._roleValue(itemData, root.labelRole, ""))
                readonly property string itemIcon: String(root._roleValue(itemData, root.iconRole, ""))
                readonly property bool segDisabled: root._isDisabled(index)
                readonly property bool selected: root.isIndexSelected(index)

                readonly property bool isVisualLeft: root.isRtl ? (index === root.count - 1) : (index === 0)
                readonly property bool isVisualRight: root.isRtl ? (index === 0) : (index === root.count - 1)

                readonly property real fullR: Math.min(root.outerRadius, root.containerHeight * 0.5)
                readonly property real rLeft: segSlot.isVisualLeft ? fullR : root.innerRadius
                readonly property real rRight: segSlot.isVisualRight ? fullR : root.innerRadius

                property bool hovered: false
                property bool pressed: false
                property bool hasKeyboardFocus: false

                function focusSlot() {
                    hasKeyboardFocus = true
                    segMouse.forceActiveFocus(Qt.TabFocusReason)
                }

                function clearSlotFocus() {
                    hasKeyboardFocus = false
                    if (segMouse.activeFocus) segMouse.focus = false
                }

                // Плавное пружинное раскрытие иконки выбора ✓ (M3 Expressive Spatial)
                readonly property bool wantCheck: segSlot.selected && root.showCheckmark
                property real checkFactor: wantCheck ? 1.0 : 0.0
                Behavior on checkFactor {
                    enabled: !root.reduceMotion
                    SpringAnimation {
                        spring: 4.8
                        damping: 0.38
                        epsilon: 0.01
                    }
                }
                readonly property real clampedCheck: Math.max(0.0, Math.min(1.06, checkFactor))

                readonly property color strokeCol: segDisabled
                    ? Qt.rgba(DaixTheme.outline.r, DaixTheme.outline.g, DaixTheme.outline.b, 0.38)
                    : DaixTheme.outline

                readonly property color contentColor: segDisabled
                    ? Qt.rgba(DaixTheme.onSurface.r, DaixTheme.onSurface.g, DaixTheme.onSurface.b, 0.38)
                    : (selected ? DaixTheme.onSecondaryContainer : DaixTheme.onSurface)

                readonly property color containerCol: segSlot.selected ? DaixTheme.secondaryContainer : "transparent"

                width: root.count > 0 ? (root.width / root.count) : 0
                height: root.minTouchHeight

                // Фокус-ринг M3 Accessibility с точным повторением радиусов крайнего/среднего сегмента
                DaixRectangle {
                    visible: segMouse.activeFocus && segSlot.hasKeyboardFocus && !segSlot.pressed && !segSlot.segDisabled
                    x: -DaixToken.dp(3)
                    y: (parent.height - root.containerHeight) * 0.5 - DaixToken.dp(3)
                    width: parent.width + DaixToken.dp(6)
                    height: root.containerHeight + DaixToken.dp(6)
                    fillColor: "transparent"
                    borderColor: DaixTheme.secondary
                    borderWidth: DaixToken.dp(3)
                    topLeftRadius: segSlot.rLeft > 0 ? (segSlot.rLeft + DaixToken.dp(3)) : DaixToken.dp(3)
                    bottomLeftRadius: segSlot.rLeft > 0 ? (segSlot.rLeft + DaixToken.dp(3)) : DaixToken.dp(3)
                    topRightRadius: segSlot.rRight > 0 ? (segSlot.rRight + DaixToken.dp(3)) : DaixToken.dp(3)
                    bottomRightRadius: segSlot.rRight > 0 ? (segSlot.rRight + DaixToken.dp(3)) : DaixToken.dp(3)
                    z: 3
                }

                // Аппаратный GPU-фон + контур сегмента на DaixRectangle
                DaixRectangle {
                    id: segBg
                    x: segSlot.isVisualLeft ? 0 : -DaixToken.dp(0.5)
                    y: (parent.height - root.containerHeight) * 0.5
                    width: parent.width + (segSlot.isVisualLeft ? 0 : DaixToken.dp(0.5))
                    height: root.containerHeight
                    fillColor: segSlot.containerCol
                    borderColor: segSlot.strokeCol
                    borderWidth: DaixToken.dp(1)
                    stateLayerColor: segSlot.contentColor
                    stateLayerOpacity: {
                        if (segSlot.segDisabled) return 0.0
                        if (segSlot.pressed) return DaixToken.pressedOpacity
                        if (segSlot.hovered) return DaixToken.hoverOpacity
                        return 0.0
                    }
                    topLeftRadius: segSlot.rLeft
                    bottomLeftRadius: segSlot.rLeft
                    topRightRadius: segSlot.rRight
                    bottomRightRadius: segSlot.rRight
                    Behavior on fillColor {
                    enabled: !root.reduceMotion
                    ColorAnimation {
                    duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                    easing.type: DaixMotion.active.effectsFast.easingType
                    }
                    }
                    }
                    Item {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: DaixToken.dp(12)
                    anchors.rightMargin: DaixToken.dp(12)
                    height: root.containerHeight
                    Row {
                    id: contentRow
                    anchors.centerIn: parent
                    width: Math.min(implicitWidth, parent.width)
                    spacing: DaixToken.dp(8)
                    layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                    readonly property bool hasCheckSlot: segSlot.checkFactor > 0.02
                    readonly property bool hasCustomIcon: segSlot.itemIcon !== "" && (!segSlot.wantCheck || root.multiSelect)
                    // Пружинный слот иконки выбора ✓ (плавно раздвигает текст при выборе)
                    Item {
                    id: checkSlotHost
                    visible: contentRow.hasCheckSlot
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.round(DaixToken.dp(18) * segSlot.clampedCheck)
                    height: DaixToken.dp(18)
                    DaixIcon {
                    anchors.centerIn: parent
                    size: DaixToken.dp(18)
                    glyph: "✓"
                    color: segSlot.contentColor
                    opacity: Math.max(0.0, Math.min(1.0, segSlot.checkFactor))
                    scale: 0.65 + 0.35 * segSlot.clampedCheck
                    reduceMotion: root.reduceMotion
                    }
                    }
                    DaixIcon {
                    id: customIconItem
                    visible: contentRow.hasCustomIcon
                    anchors.verticalCenter: parent.verticalCenter
                    size: DaixToken.dp(18)
                    source: root._isIconUrl(segSlot.itemIcon) ? segSlot.itemIcon : ""
                    glyph: root._isIconUrl(segSlot.itemIcon) ? "" : segSlot.itemIcon
                    color: segSlot.contentColor
                    reduceMotion: root.reduceMotion
                    }
                    Text {
                    id: labelText
                    visible: segSlot.itemLabel !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(
                    implicitWidth,
                    Math.max(
                    0,
                    contentRow.parent.width
                    - (contentRow.hasCheckSlot ? (checkSlotHost.width + contentRow.spacing) : 0)
                    - (contentRow.hasCustomIcon ? (customIconItem.width + contentRow.spacing) : 0)
                    )
                    )
                    text: segSlot.itemLabel
                    color: segSlot.contentColor
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: segSlot.selected
                    ? DaixType.labelLarge.emphasizedWeight
                    : DaixType.labelLarge.fontWeight
                    font.letterSpacing: segSlot.selected
                    ? DaixType.labelLarge.emphasizedLetterSpacing
                    : DaixType.labelLarge.letterSpacing
                    maximumLineCount: 1
                    elide: Text.ElideRight
                    }
                    }
                    }
                    MouseArea {
                    id: segMouse
                    anchors.fill: parent
                    enabled: !segSlot.segDisabled
                    hoverEnabled: true
                    onActiveFocusChanged: {
                    if (!activeFocus) segSlot.hasKeyboardFocus = false
                    }
                    onEntered: segSlot.hovered = true
                    onExited: {
                    segSlot.hovered = false
                    segSlot.pressed = false
                    }
                    onPressed: {
                    segSlot.hasKeyboardFocus = false
                    segSlot.pressed = true
                    }
                    onReleased: segSlot.pressed = false
                    onCanceled: {
                    segSlot.pressed = false
                    segSlot.hovered = false
                    }
                    Keys.onLeftPressed: {
                    var step = root.isRtl ? 1 : -1
                    var nextIdx = root._findNextEnabled(index, step)
                    if (nextIdx >= 0 && segRepeater.itemAt(nextIdx)) {
                    segRepeater.itemAt(nextIdx).focusSlot()
                    }
                    }
                    Keys.onRightPressed: {
                    var step = root.isRtl ? -1 : 1
                    var nextIdx = root._findNextEnabled(index, step)
                    if (nextIdx >= 0 && segRepeater.itemAt(nextIdx)) {
                    segRepeater.itemAt(nextIdx).focusSlot()
                    }
                    }
                    Keys.onReturnPressed: {
                    segSlot.focusSlot()
                    root._toggleIndex(index)
                    }
                    Keys.onSpacePressed: {
                    segSlot.focusSlot()
                    root._toggleIndex(index)
                    }
                    onClicked: {
                    segSlot.pressed = false
                    segSlot.hovered = false
                    root._clearFocusAll()
                    root._toggleIndex(index)
                    }
                    }
                    }
                    }
                    }
                    }
