import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    // Данные, макет ("standard" | "connected") и режим выбора ("action" | "single" | "multiple") M3E
    property var model: []
    property bool connected: false
    property string selectionMode: "single"
    property int currentIndex: 0
    property var selectedIndices: []
    property bool allowEmptySelection: true
    property bool uniformWidth: false
    property bool compact: false
    property bool large: false
    property int gap: root.connected ? DaixToken.dp(2) : DaixToken.dp(8)
    property bool reduceMotion: DaixMotion.reduceMotion

    property string labelRole: "label"
    property string iconRole: "icon"
    property string selectedRole: "selected"
    property string disabledRole: "disabled"

    signal buttonClicked(int index, var itemData)
    signal selectionChanged(int index, var selectedList)

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int buttonHeight: {
        if (root.large) return DaixToken.dp(48)
        if (root.compact) return DaixToken.dp(36)
        return DaixToken.dp(40)
    }

    readonly property int minTouchHeight: Math.max(DaixToken.dp(48), root.buttonHeight)

    implicitWidth: {
        if (root.count <= 0) return DaixToken.dp(180)
        var total = 0
        for (var i = 0; i < root.count; i++) {
            var itm = groupRepeater.itemAt(i)
            total += itm ? itm.preferredButtonWidth : DaixToken.dp(72)
            if (i < root.count - 1) total += root.gap
        }
        return Math.max(DaixToken.dp(160), total)
    }
    implicitHeight: root.minTouchHeight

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
        if (role === "icon" && item.leadingIcon !== undefined) {
            return item.leadingIcon
        }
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

    function _isButtonDisabled(item) {
        return Boolean(_roleValue(item, root.disabledRole, false))
    }

    function _isIndexInArray(arr, idx) {
        if (!arr || !arr.length) return false
        for (var i = 0; i < arr.length; i++) {
            if (arr[i] === idx) return true
        }
        return false
    }

    function _isButtonSelected(idx, item) {
        if (root.selectionMode === "action" || root.selectionMode === "none") {
            return false
        }
        if (root.selectionMode === "multiple") {
            if (_isIndexInArray(root.selectedIndices, idx)) return true
            return Boolean(_roleValue(item, root.selectedRole, false))
        }
        if (root.currentIndex === idx) return true
        return Boolean(_roleValue(item, root.selectedRole, false))
    }

    function _toggleSelection(idx) {
        if (root.selectionMode === "action" || root.selectionMode === "none") {
            return
        }
        if (root.selectionMode === "multiple") {
            var nextArr = []
            var found = false
            for (var i = 0; i < root.selectedIndices.length; i++) {
                var val = root.selectedIndices[i]
                if (val === idx) {
                    found = true
                } else {
                    nextArr.push(val)
                }
            }
            if (!found) {
                nextArr.push(idx)
            } else if (!root.allowEmptySelection && nextArr.length === 0) {
                nextArr.push(idx)
            }
            root.selectedIndices = nextArr
            root.currentIndex = nextArr.length > 0 ? nextArr[nextArr.length - 1] : -1
            root.selectionChanged(root.currentIndex, root.selectedIndices)
            return
        }

        if (root.currentIndex === idx) {
            if (root.allowEmptySelection) {
                root.currentIndex = -1
                root.selectedIndices = []
                root.selectionChanged(-1, [])
            }
        } else {
            root.currentIndex = idx
            root.selectedIndices = [idx]
            root.selectionChanged(idx, [idx])
        }
    }

    function _findNextEnabledIndex(startIdx, step) {
        if (root.count <= 0) return -1
        for (var offset = 1; offset <= root.count; offset++) {
            var candidate = (startIdx + step * offset + root.count * 4) % root.count
            if (!_isButtonDisabled(_itemAt(candidate))) {
                return candidate
            }
        }
        return -1
    }

    function _buttonWidthForIndex(idx) {
        if (root.count <= 0) return 0
        var totalGap = Math.max(0, root.count - 1) * root.gap
        var availW = Math.max(0, root.width - totalGap)
        if (root.uniformWidth && root.connected) {
            return availW / root.count
        }
        var sumPref = 0
        var prefs = []
        for (var i = 0; i < root.count; i++) {
            var itm = groupRepeater.itemAt(i)
            var baseW = root.uniformWidth ? DaixToken.dp(80) : (itm ? itm.preferredButtonWidth : DaixToken.dp(72))
            // В M3E Standard Button Group нажатая кнопка расширяется и мягко сжимает соседей!
            var pressBoost = (!root.connected && itm && itm.isPressed) ? DaixToken.dp(12) : 0
            var pw = baseW + pressBoost
            prefs.push(pw)
            sumPref += pw
        }
        if (sumPref <= 0) return availW / root.count
        return prefs[idx] * (availW / sumPref)
    }

    Row {
        id: groupRow
        anchors.fill: parent
        spacing: root.gap
        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            id: groupRepeater
            model: root.count

            delegate: Item {
                id: grpBtn

                readonly property var rawItem: root._itemAt(index)
                readonly property string btnLabel: String(root._roleValue(rawItem, root.labelRole, ""))
                readonly property string btnIcon: String(root._roleValue(rawItem, root.iconRole, ""))
                readonly property bool isDisabled: root._isButtonDisabled(rawItem)
                readonly property bool isSelected: root._isButtonSelected(index, rawItem)
                readonly property bool isPressed: btnMouse.pressed && !isDisabled

                function focusBtn() {
                    btnMouse.hasKeyboardFocus = true
                    btnMouse.forceActiveFocus(Qt.TabFocusReason)
                }

                readonly property int preferredButtonWidth: {
                    var lw = btnLabel !== "" ? labelMeasure.implicitWidth : 0
                    var iw = btnIcon !== "" ? DaixToken.dp(18) : 0
                    var sp = (lw > 0 && iw > 0) ? DaixToken.dp(8) : 0
                    return Math.max(DaixToken.dp(48), lw + iw + sp + DaixToken.dp(24))
                }

                property real animWidth: root._buttonWidthForIndex(index)
                Behavior on animWidth {
                    enabled: !root.reduceMotion
                    SpringAnimation { spring: 4.5; damping: 0.38; epsilon: 0.5 }
                }

                width: animWidth
                height: root.minTouchHeight
                opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0

                // Каноничный M3E морфинг углов для Connected & Standard Button Groups
                readonly property real pillR: root.buttonHeight * 0.5
                readonly property real innerR: root.connected ? DaixToken.radiusSm : pillR
                readonly property real selectedR: root.connected ? pillR : DaixToken.radiusMd
                readonly property real pressedR: DaixToken.radiusXs

                readonly property bool isVisualStart: root.isRtl ? (index === root.count - 1) : (index === 0)
                readonly property bool isVisualEnd: root.isRtl ? (index === 0) : (index === root.count - 1)

                readonly property real targetLeftR: {
                    if (isPressed) return pressedR
                    if (isSelected) return selectedR
                    if (!root.connected || root.count === 1 || isVisualStart) return pillR
                    return innerR
                }
                readonly property real targetRightR: {
                    if (isPressed) return pressedR
                    if (isSelected) return selectedR
                    if (!root.connected || root.count === 1 || isVisualEnd) return pillR
                    return innerR
                }

                property real rLeft: targetLeftR
                property real rRight: targetRightR
                Behavior on rLeft {
                    enabled: !root.reduceMotion
                    SpringAnimation { spring: 4.8; damping: 0.36; epsilon: 0.25 }
                }
                Behavior on rRight {
                    enabled: !root.reduceMotion
                    SpringAnimation { spring: 4.8; damping: 0.36; epsilon: 0.25 }
                    }
                    readonly property color bgColor: isSelected
                    ? DaixTheme.secondaryContainer
                    : (DaixTheme.darkMode ? DaixTheme.surfaceContainerHigh : DaixTheme.surfaceContainerHighest)
                    readonly property color fgColor: isSelected
                    ? DaixTheme.onSecondaryContainer
                    : DaixTheme.onSurface
                    // Фокус-ринг (только при навигации с клавиатуры)
                    Rectangle {
                    visible: btnMouse.hasKeyboardFocus && !btnMouse.pressed && !grpBtn.isDisabled
                    x: (parent.width - visualBody.width) * 0.5 - DaixToken.dp(5)
                    y: (parent.height - visualBody.height) * 0.5 - DaixToken.dp(5)
                    width: visualBody.width + DaixToken.dp(10)
                    height: visualBody.height + DaixToken.dp(10)
                    radius: Math.max(grpBtn.rLeft, grpBtn.rRight) + DaixToken.dp(5)
                    color: "transparent"
                    border.width: DaixToken.dp(3)
                    border.color: DaixTheme.secondary
                    }
                    // Аппаратный контейнер кнопки на DaixRectangle
                    DaixRectangle {
                    id: visualBody
                    anchors.centerIn: parent
                    width: parent.width
                    height: root.buttonHeight
                    fillColor: grpBtn.bgColor
                    stateLayerColor: grpBtn.fgColor
                    stateLayerOpacity: {
                    if (grpBtn.isDisabled) return 0.0
                    if (btnMouse.pressed) return DaixToken.pressedOpacity
                    if (btnMouse.isHovered) return DaixToken.hoverOpacity
                    return 0.0
                    }
                    topLeftRadius: grpBtn.rLeft
                    bottomLeftRadius: grpBtn.rLeft
                    topRightRadius: grpBtn.rRight
                    bottomRightRadius: grpBtn.rRight
                    Behavior on fillColor {
                    enabled: !root.reduceMotion
                    ColorAnimation {
                    duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                    easing.type: DaixMotion.active.effectsFast.easingType
                    }
                    }
                    Row {
                    anchors.centerIn: parent
                    spacing: (grpBtn.btnIcon !== "" && grpBtn.btnLabel !== "") ? DaixToken.dp(8) : 0
                    layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                    DaixIcon {
                    visible: grpBtn.btnIcon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    size: DaixToken.dp(18)
                    source: root._isIconUrl(grpBtn.btnIcon) ? grpBtn.btnIcon : ""
                    glyph: root._isIconUrl(grpBtn.btnIcon) ? "" : grpBtn.btnIcon
                    color: grpBtn.fgColor
                    reduceMotion: root.reduceMotion
                    }
                    Text {
                    visible: grpBtn.btnLabel !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    width: grpBtn.btnIcon !== ""
                    ? Math.max(0, Math.min(implicitWidth, visualBody.width - DaixToken.dp(42)))
                    : Math.max(0, Math.min(implicitWidth, visualBody.width - DaixToken.dp(24)))
                    horizontalAlignment: Text.AlignHCenter
                    text: grpBtn.btnLabel
                    color: grpBtn.fgColor
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: grpBtn.isSelected
                    ? DaixType.labelLarge.emphasizedWeight
                    : DaixType.labelLarge.fontWeight
                    font.letterSpacing: grpBtn.isSelected
                    ? DaixType.labelLarge.emphasizedLetterSpacing
                    : DaixType.labelLarge.letterSpacing
                    elide: Text.ElideRight
                    }
                    }
                    }
                    Text {
                    id: labelMeasure
                    visible: false
                    text: grpBtn.btnLabel
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.fontWeight
                    font.letterSpacing: DaixType.labelLarge.letterSpacing
                    }
                    MouseArea {
                    id: btnMouse
                    anchors.fill: parent
                    enabled: !grpBtn.isDisabled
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
                    var nextIdx = root._findNextEnabledIndex(index, step)
                    if (nextIdx >= 0 && groupRepeater.itemAt(nextIdx)) {
                    groupRepeater.itemAt(nextIdx).focusBtn()
                    }
                    }
                    Keys.onRightPressed: {
                    var step = root.isRtl ? -1 : 1
                    var nextIdx = root._findNextEnabledIndex(index, step)
                    if (nextIdx >= 0 && groupRepeater.itemAt(nextIdx)) {
                    groupRepeater.itemAt(nextIdx).focusBtn()
                    }
                    }
                    Keys.onReturnPressed: {
                    grpBtn.focusBtn()
                    root._toggleSelection(index)
                    root.buttonClicked(index, rawItem)
                    }
                    Keys.onSpacePressed: {
                    grpBtn.focusBtn()
                    root._toggleSelection(index)
                    root.buttonClicked(index, rawItem)
                    }
                    onClicked: {
                    isHovered = false
                    root._toggleSelection(index)
                    root.buttonClicked(index, rawItem)
                    }
                    }
                    }
                    }
                    }
                    }
