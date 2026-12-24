//DaixNavigationBar (Идеально по гидам Material 3 Expressive)
import QtQuick 2.12
import "../core"

Item {
    id: root

    // Данные, выбор и режимы отображения M3E
    property var model: []
    property int currentIndex: 0
    property bool hideLabels: false
    property bool hidden: false
    property bool showTopDivider: false
    // "auto" (переходит в horizontal при width >= 600dp как в M3E) | "vertical" | "horizontal"
    property string itemLayout: "auto"
    property bool reduceMotion: DaixMotion.reduceMotion

    // Ключи ролей для JS-объектов, ListModel или QAbstractListModel
    property string labelRole: "label"
    property string iconRole: "icon"
    property string activeIconRole: "activeIcon"
    property string badgeRole: "badge"
    property string disabledRole: "disabled"

    signal itemClicked(int index, var itemData)
    signal selectionChanged(int index)
    signal currentIndexChangedByUser(int index, var itemData)

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property bool hasAnyLabel: {
        if (root.hideLabels) return false
        for (var i = 0; i < count; i++) {
            var lbl = String(_roleValue(_itemAt(i), root.labelRole, ""))
            if (lbl !== "") return true
        }
        return false
    }

    readonly property bool isHorizontalItems: {
        if (!root.hasAnyLabel) return false
        if (root.itemLayout === "horizontal") return true
        if (root.itemLayout === "vertical") return false
        return root.width >= DaixToken.dp(600)
    }

    // Спека M3E: 64 dp для horizontal / без подписей, 80 dp для классического vertical с подписями
    readonly property int barHeight: (root.hasAnyLabel && !root.isHorizontalItems)
        ? DaixToken.dp(80)
        : DaixToken.dp(64)

    readonly property int indicatorWidth: {
        if (root.isHorizontalItems) return Math.min(DaixToken.dp(144), (root.width / Math.max(1, root.count)) - DaixToken.dp(16))
        return root.count >= 5 ? DaixToken.dp(56) : DaixToken.dp(64)
    }
    readonly property int indicatorHeight: root.isHorizontalItems ? DaixToken.dp(40) : DaixToken.dp(32)

    // Пружинный прогресс показа/скрытия бара (hidden: false -> 1, true -> 0)
    property real revealFactor: root.hidden ? 0.0 : 1.0
    Behavior on revealFactor {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 3.8
            damping: 0.35
            epsilon: 0.005
        }
    }

    implicitWidth: DaixToken.dp(360)
    implicitHeight: Math.max(0, barHeight * revealFactor)
    height: barHeight
    visible: revealFactor > 0.005 || !root.hidden

    transform: Translate {
        x: 0
        y: (root.barHeight + DaixToken.dp(8)) * (1.0 - Math.max(0.0, Math.min(1.05, root.revealFactor)))
    }

    readonly property real indicatorY: (root.hasAnyLabel && !root.isHorizontalItems)
        ? DaixToken.dp(12)
        : (root.barHeight - root.indicatorHeight) * 0.5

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
        if (role === "activeIcon" && item.activeGlyph !== undefined) {
            return item.activeGlyph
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

    function _isItemDisabled(item) {
        return Boolean(_roleValue(item, root.disabledRole, false))
    }

    function _selectIndex(idx, emitClick) {
        if (idx < 0 || idx >= root.count) return
        var data = _itemAt(idx)
        if (_isItemDisabled(data)) return
        var changed = (root.currentIndex !== idx)
        if (changed) {
            root.currentIndex = idx
            root.selectionChanged(idx)
            root.currentIndexChangedByUser(idx, data)
        }
        if (emitClick) {
            root.itemClicked(idx, data)
        }
    }

    function _findNextEnabledIndex(startIdx, step) {
        if (root.count <= 0) return -1
        for (var offset = 1; offset <= root.count; offset++) {
            var candidate = (startIdx + step * offset + root.count * 4) % root.count
            if (!_isItemDisabled(_itemAt(candidate))) {
                return candidate
            }
        }
        return -1
    }

    // Фон нижней навигационной панели (surfaceContainer по M3E)
    Rectangle {
        anchors.fill: parent
        color: DaixTheme.surfaceContainer
    }

    // Опциональный верхний разделитель
    Rectangle {
        visible: root.showTopDivider
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: DaixToken.dp(1)
        color: DaixTheme.outlineVariant
    }

    // Слоты элементов навигации
    Row {
        anchors.fill: parent
        spacing: 0
        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            id: barRepeater
            model: root.count

            delegate: Item {
                id: navSlot

                readonly property var rawItem: root._itemAt(index)
                readonly property string itemLabel: String(root._roleValue(rawItem, root.labelRole, ""))
                readonly property string baseIcon: String(root._roleValue(rawItem, root.iconRole, ""))
                readonly property string selIcon: String(root._roleValue(rawItem, root.activeIconRole, baseIcon))
                readonly property string itemIcon: isSelected ? selIcon : baseIcon
                readonly property string itemBadge: {
                    var b = root._roleValue(rawItem, root.badgeRole, "")
                    return (b !== null && b !== undefined) ? String(b) : ""
                }
                readonly property bool isDotBadge: itemBadge === "•" || itemBadge.toLowerCase() === "dot"
                readonly property bool isDisabled: root._isItemDisabled(rawItem)
                readonly property bool isSelected: root.currentIndex === index

                function focusSlot() {
                    slotMouse.hasKeyboardFocus = true
                    slotMouse.forceActiveFocus(Qt.TabFocusReason)
                }

                readonly property color fgColor: isSelected
                    ? DaixTheme.onSecondaryContainer
                    : DaixTheme.onSurfaceVariant

                readonly property color labelColor: isSelected
                    ? (root.isHorizontalItems ? DaixTheme.onSecondaryContainer : DaixTheme.onSurface)
                    : DaixTheme.onSurfaceVariant

                width: root.count > 0 ? root.width / root.count : 0
                height: root.barHeight
                opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0

                // Пружинное раскрытие/сжатие пилюли в своём слоте (M3E spatial)
                // Упругая M3E-пружина без бесконечного субпиксельного дребезга
                property real pillProgress: navSlot.isSelected ? 1.0 : 0.0
                Behavior on pillProgress {
                    enabled: !root.reduceMotion
                    NumberAnimation {
                        duration: 240
                        easing.type: Easing.OutBack
                        easing.overshoot: 1.15
                    }
                }


                // Микро-отскок иконки при выборе вкладки (M3 Expressive tactile bounce)
                property real iconBounce: 1.0
                onIsSelectedChanged: {
                    if (isSelected && !root.reduceMotion) {
                        iconBounce = 1.14
                        bounceResetTimer.restart()
                    } else {
                        iconBounce = 1.0
                    }
                }
                Timer {
                    id: bounceResetTimer
                    interval: 110
                    onTriggered: navSlot.iconBounce = 1.0
                }
                Behavior on iconBounce {
                    enabled: !root.reduceMotion
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }


                // Фокус-ринг (только при навигации с клавиатуры)
                Rectangle {
                    visible: slotMouse.activeFocus && slotMouse.hasKeyboardFocus && !slotMouse.pressed && !navSlot.isDisabled
                    anchors.fill: parent
                    anchors.margins: DaixToken.dp(4)
                    radius: DaixToken.radiusLg
                    color: "transparent"
                    border.width: DaixToken.dp(3)
                    border.color: DaixTheme.secondary
                }

                // Активный индикатор-пилюля внутри слота
                readonly property real pillFactorClamped: Math.max(0.0, Math.min(1.08, navSlot.pillProgress))
                readonly property real pillAlphaClamped: Math.max(0.0, Math.min(1.0, navSlot.pillProgress))
                Rectangle {
                    id: slotIndicator
                    visible: pillAlphaClamped > 0.005
                    readonly property real targetW: root.indicatorWidth
                    readonly property real curW: Math.round(Math.max(
                        DaixToken.dp(24),
                        targetW * (0.40 + 0.60 * navSlot.pillFactorClamped)
                    ))
                    x: Math.round((parent.width - curW) * 0.5)
                    y: root.indicatorY
                    width: curW
                    height: root.indicatorHeight
                    radius: root.indicatorHeight * 0.5
                    color: DaixTheme.secondaryContainer
                    opacity: pillAlphaClamped
                }

                // State layer (hover / pressed) по форме индикатора без залипания
                Rectangle {
                x: (parent.width - root.indicatorWidth) * 0.5
                y: root.indicatorY
                width: root.indicatorWidth
                height: root.indicatorHeight
                radius: root.indicatorHeight * 0.5
                color: navSlot.fgColor
                opacity: {
                if (navSlot.isDisabled) return 0.0
                if (slotMouse.pressed) return DaixToken.pressedOpacity
                if (slotMouse.isHovered) return DaixToken.hoverOpacity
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
                // Контент для горизонтального режима M3E (иконка + подпись в ряд внутри пилюли)
                Row {
                    visible: root.isHorizontalItems
                    anchors.centerIn: slotIndicator
                spacing: DaixToken.dp(8)
                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                DaixIcon {
                visible: navSlot.itemIcon !== ""
                anchors.verticalCenter: parent.verticalCenter
                size: DaixToken.dp(22)
                source: root._isIconUrl(navSlot.itemIcon) ? navSlot.itemIcon : ""
                glyph: root._isIconUrl(navSlot.itemIcon) ? "" : navSlot.itemIcon
                color: navSlot.fgColor
                reduceMotion: root.reduceMotion
                scale: navSlot.iconBounce
                }
                Text {
                visible: navSlot.itemLabel !== ""
                anchors.verticalCenter: parent.verticalCenter
                width: Math.min(implicitWidth, Math.max(0, root.indicatorWidth - DaixToken.dp(44)))
                text: navSlot.itemLabel
                color: navSlot.labelColor
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.labelMedium.pixelSize
                font.weight: navSlot.isSelected
                ? DaixType.labelMedium.emphasizedWeight
                : DaixType.labelMedium.fontWeight
                font.letterSpacing: navSlot.isSelected
                ? DaixType.labelMedium.emphasizedLetterSpacing
                : DaixType.labelMedium.letterSpacing
                elide: Text.ElideRight
                }
                }
                // Область иконки + бейдж для классического вертикального режима
                Item {
                id: iconContainer
                visible: !root.isHorizontalItems
                x: (parent.width - root.indicatorWidth) * 0.5
                y: root.indicatorY
                width: root.indicatorWidth
                height: root.indicatorHeight
                DaixIcon {
                id: slotIcon
                anchors.centerIn: parent
                visible: navSlot.itemIcon !== ""
                size: DaixToken.dp(24)
                source: root._isIconUrl(navSlot.itemIcon) ? navSlot.itemIcon : ""
                glyph: root._isIconUrl(navSlot.itemIcon) ? "" : navSlot.itemIcon
                color: navSlot.fgColor
                reduceMotion: root.reduceMotion
                scale: navSlot.iconBounce
                }
                // Компактный точечный бейдж (6 dp) строго у верхнего правого угла иконки 24x24 dp
                Rectangle {
                visible: navSlot.itemBadge !== "" && navSlot.isDotBadge
                x: (parent.width + DaixToken.dp(24)) * 0.5 - DaixToken.dp(4)
                y: (parent.height - DaixToken.dp(24)) * 0.5
                width: DaixToken.dp(6)
                height: DaixToken.dp(6)
                radius: DaixToken.dp(3)
                color: DaixTheme.error
                }
                // Числовой/текстовый бейдж (16 dp высота) у правого верхнего угла иконки
                Rectangle {
                visible: navSlot.itemBadge !== "" && !navSlot.isDotBadge
                x: (parent.width + DaixToken.dp(24)) * 0.5 - DaixToken.dp(8)
                y: (parent.height - DaixToken.dp(24)) * 0.5 - DaixToken.dp(4)
                width: Math.max(DaixToken.dp(16), badgeLabel.implicitWidth + DaixToken.dp(8))
                height: DaixToken.dp(16)
                radius: DaixToken.dp(8)
                color: DaixTheme.error
                Text {
                id: badgeLabel
                anchors.centerIn: parent
                text: navSlot.itemBadge
                color: DaixTheme.onError
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixToken.sp(10)
                font.weight: Font.Bold
                }
                }
                }
                // Подпись пункта в вертикальном режиме (12 dp / labelMedium, 4 dp ниже индикатора)
                Text {
                visible: root.hasAnyLabel && !root.isHorizontalItems && navSlot.itemLabel !== ""
                x: DaixToken.dp(4)
                y: root.indicatorY + root.indicatorHeight + DaixToken.dp(4)
                width: parent.width - DaixToken.dp(8)
                horizontalAlignment: Text.AlignHCenter
                text: navSlot.itemLabel
                color: navSlot.labelColor
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.labelMedium.pixelSize
                font.weight: navSlot.isSelected
                ? DaixType.labelMedium.emphasizedWeight
                : DaixType.labelMedium.fontWeight
                font.letterSpacing: navSlot.isSelected
                ? DaixType.labelMedium.emphasizedLetterSpacing
                : DaixType.labelMedium.letterSpacing
                elide: Text.ElideRight
                }
                MouseArea {
                id: slotMouse
                anchors.fill: parent
                enabled: !navSlot.isDisabled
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
                var nextIdx = root._findNextEnabledIndex(index, step)
                if (nextIdx >= 0) {
                var prevSlot = barRepeater.itemAt(nextIdx)
                if (prevSlot) prevSlot.focusSlot()
                }
                }
                Keys.onRightPressed: {
                var step = root.isRtl ? -1 : 1
                var nextIdx = root._findNextEnabledIndex(index, step)
                if (nextIdx >= 0) {
                var nextSlot = barRepeater.itemAt(nextIdx)
                if (nextSlot) nextSlot.focusSlot()
                }
                }
                Keys.onReturnPressed: {
                navSlot.focusSlot()
                root._selectIndex(index, true)
                }
                Keys.onSpacePressed: {
                navSlot.focusSlot()
                root._selectIndex(index, true)
                }
                onClicked: {
                isHovered = false
                root._selectIndex(index, true)
                }
                }
                }
                }
                }
                }
