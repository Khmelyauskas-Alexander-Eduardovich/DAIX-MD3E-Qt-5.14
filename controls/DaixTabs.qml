//DaixTabs
import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    // Данные и выбор M3 / M3E
    property var model: []
    property int currentIndex: 0
    property bool primary: true
    property bool scrollable: false
    property bool showDivider: true
    property bool reduceMotion: DaixMotion.reduceMotion

    // Ключи ролей для JS-объектов, ListModel или QAbstractListModel
    property string labelRole: "label"
    property string iconRole: "icon"
    property string badgeRole: "badge"
    property string disabledRole: "disabled"

    signal tabClicked(int index, var itemData)
    signal selectionChanged(int index)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    readonly property bool hasAnyIcon: {
        for (var i = 0; i < count; i++) {
            var ic = String(_roleValue(_itemAt(i), root.iconRole, ""))
            if (ic !== "") return true
        }
        return false
    }

    readonly property int tabHeight: {
        if (root.primary && root.hasAnyIcon) return DaixToken.dp(64)
        return DaixToken.dp(48)
    }

    readonly property int indicatorThickness: root.primary ? DaixToken.dp(3) : DaixToken.dp(2)
    readonly property int indicatorTopCorner: root.primary ? DaixToken.dp(3) : DaixToken.dp(2)

    implicitWidth: DaixToken.dp(360)
    implicitHeight: tabHeight + (showDivider ? DaixToken.dp(1) : 0)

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

    function _isTabDisabled(item) {
        return Boolean(_roleValue(item, root.disabledRole, false))
    }

    function _tabWidthAt(idx) {
        if (root.count <= 0) return 0
        if (!root.scrollable) {
            return root.width / root.count
        }
        var item = tabRepeater.itemAt(idx)
        if (item && item.preferredTabWidth > 0) {
            return item.preferredTabWidth
        }
        return DaixToken.dp(96)
    }

    function _tabXAt(idx) {
        var tabW = _tabWidthAt(idx)
        if (root.isRtl) {
            var rightAccum = 0
            for (var r = 0; r < idx && r < root.count; r++) {
                rightAccum += _tabWidthAt(r)
            }
            return Math.max(0, tabFlick.contentWidth - rightAccum - tabW)
        }
        var xPos = 0
        for (var i = 0; i < idx && i < root.count; i++) {
            xPos += _tabWidthAt(i)
        }
        return xPos
    }

    function _indicatorWidthForIndex(idx) {
        var w = _tabWidthAt(idx)
        if (w <= 0) return 0
        if (!root.primary) return w
        var item = tabRepeater.itemAt(idx)
        if (item && item.contentWidth > 0) {
            return Math.min(w - DaixToken.dp(16), Math.max(DaixToken.dp(24), item.contentWidth))
        }
        return Math.max(DaixToken.dp(24), w - DaixToken.dp(32))
    }

    function _indicatorXForIndex(idx) {
        var tabX = _tabXAt(idx)
        var tabW = _tabWidthAt(idx)
        var indW = _indicatorWidthForIndex(idx)
        return tabX + (tabW - indW) * 0.5
    }

    function _ensureTabVisible(idx) {
        if (!root.scrollable || idx < 0 || idx >= root.count) return
        var tx = _tabXAt(idx)
        var tw = _tabWidthAt(idx)
        var maxScroll = Math.max(0, tabFlick.contentWidth - tabFlick.width)
        var targetScroll = Math.max(0, Math.min(maxScroll, tx + tw * 0.5 - tabFlick.width * 0.5))
        tabFlick.contentX = targetScroll
    }

    function _findNextEnabledTab(startIdx, step) {
        if (root.count <= 0) return -1
        for (var offset = 1; offset <= root.count; offset++) {
            var candidate = (startIdx + step * offset + root.count * 4) % root.count
            if (!_isTabDisabled(_itemAt(candidate))) return candidate
        }
        return -1
    }

    // Пружинный трекер активного индикатора (M3E spatial)
    property int trackedIndex: currentIndex >= 0 ? currentIndex : 0
    property real indAnimProgress: 1.0
    property real prevIndX: _indicatorXForIndex(trackedIndex)
    property real prevIndW: _indicatorWidthForIndex(trackedIndex)

    readonly property real targetIndX: root.count > 0 ? _indicatorXForIndex(trackedIndex) : 0
    readonly property real targetIndW: root.count > 0 ? _indicatorWidthForIndex(trackedIndex) : 0
    readonly property real springT: DaixMotion.springProgress(
        indAnimProgress,
        DaixMotion.active.spatialFast
    )
    readonly property real currentIndX: prevIndX + (targetIndX - prevIndX) * springT
    readonly property real currentIndW: prevIndW + (targetIndW - prevIndW) * springT

    onCurrentIndexChanged: {
        if (root.currentIndex < 0 || root.currentIndex >= root.count) return
        _ensureTabVisible(root.currentIndex)
        if (root.reduceMotion) {
            trackedIndex = root.currentIndex
            prevIndX = _indicatorXForIndex(trackedIndex)
            prevIndW = _indicatorWidthForIndex(trackedIndex)
            indAnimProgress = 1.0
            return
        }
        prevIndX = currentIndX
        prevIndW = currentIndW
        trackedIndex = root.currentIndex
        indAnim.stop()
        indAnimProgress = 0.0
        indAnim.start()
    }

    onWidthChanged: {
        if (root.reduceMotion || !indAnim.running) {
            prevIndX = targetIndX
            prevIndW = targetIndW
            indAnimProgress = 1.0
        }
    }

    NumberAnimation {
        id: indAnim
        target: root
        property: "indAnimProgress"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.Linear
        onStopped: {
            root.prevIndX = root.targetIndX
            root.prevIndW = root.targetIndW
        }
    }

    // Фон панели вкладок
    Rectangle {
        anchors.fill: parent
        color: DaixTheme.surface
    }

    Flickable {
        id: tabFlick
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: root.tabHeight
        interactive: root.scrollable
        clip: true
        contentWidth: {
            if (root.count <= 0) return width
            if (!root.scrollable) return width
            var total = 0
            for (var i = 0; i < root.count; i++) {
                total += _tabWidthAt(i)
            }
            return Math.max(width, total)
        }
        contentHeight: root.tabHeight

        Behavior on contentX {
            enabled: !root.reduceMotion && root.scrollable
            NumberAnimation {
                duration: DaixMotion.duration(DaixMotion.active.spatialFast)
                easing.type: Easing.OutCubic
            }
        }

        Item {
            width: tabFlick.contentWidth
            height: root.tabHeight

            Row {
                id: tabRow
                height: parent.height
                spacing: 0
                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

                Repeater {
                    id: tabRepeater
                    model: root.count

                    delegate: Item {
                        id: tabItem

                        readonly property var rawItem: root._itemAt(index)
                        readonly property string tabLabel: String(root._roleValue(rawItem, root.labelRole, ""))
                        readonly property string tabIcon: String(root._roleValue(rawItem, root.iconRole, ""))
                        readonly property bool isDisabled: root._isTabDisabled(rawItem)
                        readonly property bool isSelected: root.currentIndex === index

                        function focusTab() {
                            tabMouse.hasKeyboardFocus = true
                            tabMouse.forceActiveFocus(Qt.TabFocusReason)
                        }

                        readonly property int contentWidth: {
                            var lw = tabLabel !== "" ? labelText.implicitWidth : 0
                            var iw = tabIcon !== "" ? DaixToken.dp(24) : 0
                            if (lw > 0 && iw > 0 && !root.primary) {
                                return lw + iw + DaixToken.dp(8)
                            }
                            return Math.max(lw, iw)
                        }

                        readonly property int preferredTabWidth: {
                            return Math.max(DaixToken.dp(90), contentWidth + DaixToken.dp(32))
                        }

                        width: root.scrollable ? preferredTabWidth : (root.count > 0 ? root.width / root.count : 0)
                        height: parent.height
                        opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0
                        readonly property color activeColor: root.primary ? DaixTheme.primary : DaixTheme.onSurface
                        readonly property color inactiveColor: DaixTheme.onSurfaceVariant
                        readonly property color fgColor: isSelected ? activeColor : inactiveColor
                        // State layer (hover / pressed) без залипания
                        Rectangle {
                        anchors.fill: parent
                        color: tabItem.fgColor
                        opacity: {
                        if (tabItem.isDisabled) return 0.0
                        if (tabMouse.pressed) return DaixToken.pressedOpacity
                        if (tabMouse.isHovered) return DaixToken.hoverOpacity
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
                        // Фокус-ринг (только при навигации с клавиатуры)
                        Rectangle {
                        visible: tabMouse.activeFocus && tabMouse.hasKeyboardFocus && !tabMouse.pressed && !tabItem.isDisabled
                        anchors.fill: parent
                        anchors.margins: DaixToken.dp(2)
                        radius: DaixToken.radiusMd
                        color: "transparent"
                        border.width: DaixToken.dp(3)
                        border.color: DaixTheme.secondary
                        }
                        // Контент вкладки: вертикальный стек для Primary, горизонтальный для Secondary
                        Loader {
                        anchors.centerIn: parent
                        width: Math.max(0, tabItem.width - DaixToken.dp(16))
                        sourceComponent: root.primary ? primaryContent : secondaryContent
                        }
                        Component {
                        id: primaryContent
                        Column {
                        width: parent.width
                        spacing: DaixToken.dp(2)
                        DaixIcon {
                        visible: tabItem.tabIcon !== ""
                        anchors.horizontalCenter: parent.horizontalCenter
                        size: DaixToken.dp(24)
                        source: root._isIconUrl(tabItem.tabIcon) ? tabItem.tabIcon : ""
                        glyph: root._isIconUrl(tabItem.tabIcon) ? "" : tabItem.tabIcon
                        color: tabItem.fgColor
                        reduceMotion: root.reduceMotion
                        }
                        Text {
                        id: primaryLabel
                        visible: tabItem.tabLabel !== ""
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: tabItem.tabLabel
                        color: tabItem.fgColor
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.titleSmall.pixelSize
                        font.weight: tabItem.isSelected
                        ? DaixType.titleSmall.emphasizedWeight
                        : DaixType.titleSmall.fontWeight
                        font.letterSpacing: tabItem.isSelected
                        ? DaixType.titleSmall.emphasizedLetterSpacing
                        : DaixType.titleSmall.letterSpacing
                        elide: Text.ElideRight
                        }
                        }
                        }
                        Component {
                        id: secondaryContent
                        Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: DaixToken.dp(8)
                        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                        DaixIcon {
                        id: secIcon
                        visible: tabItem.tabIcon !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        size: DaixToken.dp(24)
                        source: root._isIconUrl(tabItem.tabIcon) ? tabItem.tabIcon : ""
                        glyph: root._isIconUrl(tabItem.tabIcon) ? "" : tabItem.tabIcon
                        color: tabItem.fgColor
                        reduceMotion: root.reduceMotion
                        }
                        Text {
                        id: secondaryLabel
                        visible: tabItem.tabLabel !== ""
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.min(
                        implicitWidth,
                        Math.max(0, tabItem.width - DaixToken.dp(16) - (secIcon.visible ? (secIcon.width + DaixToken.dp(8)) : 0))
                        )
                        text: tabItem.tabLabel
                        color: tabItem.fgColor
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.titleSmall.pixelSize
                        font.weight: tabItem.isSelected
                        ? DaixType.titleSmall.emphasizedWeight
                        : DaixType.titleSmall.fontWeight
                        font.letterSpacing: tabItem.isSelected
                        ? DaixType.titleSmall.emphasizedLetterSpacing
                        : DaixType.titleSmall.letterSpacing
                        elide: Text.ElideRight
                        }
                        }
                        }
                        // Скрытый измеритель ширины текста для точного расчёта индикатора
                        Text {
                        id: labelText
                        visible: false
                        text: tabItem.tabLabel
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.titleSmall.pixelSize
                        font.weight: tabItem.isSelected
                        ? DaixType.titleSmall.emphasizedWeight
                        : DaixType.titleSmall.fontWeight
                        font.letterSpacing: tabItem.isSelected
                        ? DaixType.titleSmall.emphasizedLetterSpacing
                        : DaixType.titleSmall.letterSpacing
                        }
                        MouseArea {
                        id: tabMouse
                        anchors.fill: parent
                        enabled: !tabItem.isDisabled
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
                        Keys.onLeftPressed: {
                        var step = root.isRtl ? 1 : -1
                        var nIdx = root._findNextEnabledTab(index, step)
                        if (nIdx >= 0 && tabRepeater.itemAt(nIdx)) {
                        tabRepeater.itemAt(nIdx).focusTab()
                        }
                        }
                        Keys.onRightPressed: {
                        var step = root.isRtl ? -1 : 1
                        var nIdx = root._findNextEnabledTab(index, step)
                        if (nIdx >= 0 && tabRepeater.itemAt(nIdx)) {
                        tabRepeater.itemAt(nIdx).focusTab()
                        }
                        }
                        Keys.onReturnPressed: {
                        tabItem.focusTab()
                        clicked(null)
                        }
                        Keys.onSpacePressed: {
                        tabItem.focusTab()
                        clicked(null)
                        }
                        onClicked: {
                        isHovered = false
                        if (root.currentIndex !== index) {
                        root.currentIndex = index
                        root.selectionChanged(index)
                        }
                        root.tabClicked(index, rawItem)
                        }
                        }
                        }
                        }
                        }
                        // Активный индикатор вкладки на DaixRectangle (скруглены только верхние углы!)
                        DaixRectangle {
                        id: activeIndicator
                        visible: root.count > 0 && root.currentIndex >= 0 && root.currentIndex < root.count
                        x: root.currentIndX
                        y: parent.height - root.indicatorThickness
                        width: Math.max(0, root.currentIndW)
                        height: root.indicatorThickness
                        fillColor: DaixTheme.primary
                        topLeftRadius: root.indicatorTopCorner
                        topRightRadius: root.indicatorTopCorner
                        bottomLeftRadius: 0
                        bottomRightRadius: 0
                        }
                        }
                        }
                        // Нижняя разделительная линия панели вкладок
                        Rectangle {
                        visible: root.showDivider
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: DaixToken.dp(1)
                        color: DaixTheme.outlineVariant
                        }
                        }
