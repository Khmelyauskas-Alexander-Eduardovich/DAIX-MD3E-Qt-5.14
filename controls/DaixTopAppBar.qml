import QtQuick 2.12
import "../core"

Item {
    id: root

    // Вариант ("small" | "centerAligned" | "medium" | "large") и состояние
    property string variant: "small"
    property string title: ""
    property string subtitle: ""
    property string navigationIcon: ""
    property bool showNavigationIcon: navigationIcon !== ""
    property var actions: []

    property bool scrolled: false
    property real scrollOffset: 0.0
    property bool collapsible: true
    property bool hidden: false
    property bool showBottomDivider: false
    property bool reduceMotion: DaixMotion.reduceMotion

    // Ключи ролей для элементов массива actions
    property string actionIconRole: "icon"
    property string actionLabelRole: "label"
    property string actionDisabledRole: "disabled"

    signal navigationClicked()
    signal actionClicked(int index, var actionData)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int actionCount: {
        if (!actions) return 0
        if (actions.count !== undefined) return actions.count
        if (actions.length !== undefined) return actions.length
        return 0
    }

    readonly property int compactHeight: DaixToken.dp(64)
    readonly property int expandedHeight: {
        if (root.variant === "large") return DaixToken.dp(152)
        if (root.variant === "medium") return DaixToken.dp(112)
        return DaixToken.dp(64)
    }

    // Нормализованный прогресс коллапса при прокрутке (0 = развёрнут, 1 = сжат до 64 dp)
    readonly property real collapseRatio: {
        if (!root.collapsible || root.expandedHeight <= root.compactHeight) return 0.0
        var travel = Math.max(1, root.expandedHeight - root.compactHeight)
        return Math.max(0.0, Math.min(1.0, root.scrollOffset / travel))
    }

    readonly property bool isScrolledState: root.scrolled || root.scrollOffset > 0.5 || root.collapseRatio > 0.05

    // Прогресс показа/скрытия бара (hidden: false -> 1.0, true -> 0.0)
    property real revealFactor: root.hidden ? 0.0 : 1.0

    onHiddenChanged: {
        revealAnim.stop()
        var targetVal = root.hidden ? 0.0 : 1.0
        if (root.reduceMotion) {
            revealFactor = targetVal
            return
        }
        revealAnim.to = targetVal
        revealAnim.start()
    }

    NumberAnimation {
        id: revealAnim
        target: root
        property: "revealFactor"
        duration: DaixMotion.duration(DaixMotion.active.spatialDefault)
        easing.type: DaixMotion.active.spatialDefault.easingType
    }

    readonly property real currentBarHeight: root.expandedHeight + (root.compactHeight - root.expandedHeight) * root.collapseRatio

    implicitWidth: DaixToken.dp(360)
    implicitHeight: Math.max(0, currentBarHeight * revealFactor)
    height: currentBarHeight
    visible: revealFactor > 0.005 || !root.hidden

    transform: Translate {
        x: 0
        y: -(root.currentBarHeight + DaixToken.dp(8)) * (1.0 - Math.max(0.0, Math.min(1.2, root.revealFactor)))
    }

    readonly property color containerColor: {
        if (root.isScrolledState) {
            return DaixTheme.darkMode ? DaixTheme.surfaceContainerHigh : DaixTheme.surfaceContainer
        }
        return DaixTheme.surface
    }

    readonly property color contentColor: DaixTheme.onSurface
    readonly property color subContentColor: DaixTheme.onSurfaceVariant

    function _actionAt(idx) {
        if (!actions || idx < 0 || idx >= actionCount) return null
        if (typeof actions.get === "function") return actions.get(idx)
        return actions[idx]
    }

    function _actionRoleValue(act, role, fallback) {
        if (!act) return fallback
        if (typeof act === "string") {
            return role === root.actionIconRole ? act : fallback
        }
        if (act[role] !== undefined) return act[role]
        if (role === "icon" && act.leadingIcon !== undefined) return act.leadingIcon
        if (role === "label" && act.title !== undefined) return act.title
        return fallback
    }

    function _isActionDisabled(act) {
        return Boolean(_actionRoleValue(act, root.actionDisabledRole, false))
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

    function _findNextEnabledAction(startIdx, step) {
        if (root.actionCount <= 0) return -1
        for (var offset = 1; offset <= root.actionCount; offset++) {
            var candidate = (startIdx + step * offset + root.actionCount * 4) % root.actionCount
            if (!_isActionDisabled(_actionAt(candidate))) {
                return candidate
            }
        }
        return -1
    }

    // Фон верхней панели
    Rectangle {
        anchors.fill: parent
        color: root.containerColor
        Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                easing.type: DaixMotion.active.effectsFast.easingType
            }
        }
    }


    // Верхняя полоса 64 dp (навигация, компактный/центрированный заголовок, действия)
    Item {
        id: topRow
        x: 0
        y: 0
        width: parent.width
        height: root.compactHeight

        // Левый/ведущий слот навигации (минимум 48 dp touch target)
        Item {
            id: navButton
            visible: root.showNavigationIcon
            width: Math.max(DaixToken.dp(48), DaixToken.dp(56))
            height: root.compactHeight
            x: root.isRtl ? (parent.width - width) : 0
            y: 0

            Rectangle {
                visible: navMouse.activeFocus && navMouse.hasKeyboardFocus && !navMouse.pressed
                x: (parent.width - DaixToken.dp(48)) * 0.5 - DaixToken.dp(2)
                y: (parent.height - DaixToken.dp(48)) * 0.5 - DaixToken.dp(2)
                width: DaixToken.dp(52)
                height: DaixToken.dp(52)
                radius: DaixToken.radiusFull
                color: "transparent"
                border.width: DaixToken.dp(3)
                border.color: DaixTheme.secondary
            }

            Rectangle {
                x: (parent.width - DaixToken.dp(40)) * 0.5
                y: (parent.height - DaixToken.dp(40)) * 0.5
                width: DaixToken.dp(40)
                height: DaixToken.dp(40)
                radius: DaixToken.radiusFull
                color: root.contentColor
                opacity: {
                    if (navMouse.pressed) return DaixToken.pressedOpacity
                    if (navMouse.isHovered) return DaixToken.hoverOpacity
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

            DaixIcon {
                anchors.centerIn: parent
                size: DaixToken.dp(24)
                source: root._isIconUrl(root.navigationIcon) ? root.navigationIcon : ""
                glyph: root._isIconUrl(root.navigationIcon) ? "" : root.navigationIcon
                mirrorInRtl: true
                color: root.contentColor
                reduceMotion: root.reduceMotion
            }

            MouseArea {
                id: navMouse
                anchors.fill: parent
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
                Keys.onPressed: {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        hasKeyboardFocus = true
                        navMouse.forceActiveFocus(Qt.TabFocusReason)
                        root.navigationClicked()
                        event.accepted = true
                    }
                }
                onClicked: {
                    isHovered = false
                    root.navigationClicked()
                }
            }
        }

        // Правый/ведомый блок кнопок действий (каждая слот-кнопка >= 48 dp)
        Row {
            id: actionsRow
            visible: root.actionCount > 0
            height: root.compactHeight
            anchors.verticalCenter: parent.verticalCenter
            x: root.isRtl ? DaixToken.dp(4) : (parent.width - width - DaixToken.dp(4))
            spacing: 0
            layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

            Repeater {
                id: actionRepeater
                model: root.actionCount

                delegate: Item {
                    id: actBtn

                    readonly property var actItem: root._actionAt(index)
                    readonly property string actIcon: String(root._actionRoleValue(actItem, root.actionIconRole, ""))
                    readonly property string actLabel: String(root._actionRoleValue(actItem, root.actionLabelRole, ""))
                    readonly property bool isDisabled: root._isActionDisabled(actItem)
                    function focusAction() {
                        actMouse.hasKeyboardFocus = true
                        actMouse.forceActiveFocus(Qt.TabFocusReason)
                        }
                        width: DaixToken.dp(48)
                        height: root.compactHeight
                        opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0
                        Rectangle {
                        visible: actMouse.activeFocus && actMouse.hasKeyboardFocus && !actMouse.pressed && !actBtn.isDisabled
                        x: (parent.width - DaixToken.dp(44)) * 0.5 - DaixToken.dp(2)
                        y: (parent.height - DaixToken.dp(44)) * 0.5 - DaixToken.dp(2)
                        width: DaixToken.dp(48)
                        height: DaixToken.dp(48)
                        radius: DaixToken.radiusFull
                        color: "transparent"
                        border.width: DaixToken.dp(3)
                        border.color: DaixTheme.secondary
                        }
                        Rectangle {
                        x: (parent.width - DaixToken.dp(40)) * 0.5
                        y: (parent.height - DaixToken.dp(40)) * 0.5
                        width: DaixToken.dp(40)
                        height: DaixToken.dp(40)
                        radius: DaixToken.radiusFull
                        color: root.contentColor
                        opacity: {
                        if (actBtn.isDisabled) return 0.0
                        if (actMouse.pressed) return DaixToken.pressedOpacity
                        if (actMouse.isHovered) return DaixToken.hoverOpacity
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
                        DaixIcon {
                        anchors.centerIn: parent
                        visible: actBtn.actIcon !== ""
                        size: DaixToken.dp(24)
                        source: root._isIconUrl(actBtn.actIcon) ? actBtn.actIcon : ""
                        glyph: root._isIconUrl(actBtn.actIcon) ? "" : actBtn.actIcon
                        color: root.contentColor
                        reduceMotion: root.reduceMotion
                        }
                        Text {
                        anchors.centerIn: parent
                        visible: actBtn.actIcon === "" && actBtn.actLabel !== ""
                        text: actBtn.actLabel.length > 0 ? actBtn.actLabel.charAt(0).toUpperCase() : ""
                        color: root.contentColor
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.labelLarge.pixelSize
                        font.weight: DaixType.labelLarge.emphasizedWeight
                        }
                        MouseArea {
                        id: actMouse
                        anchors.fill: parent
                        enabled: !actBtn.isDisabled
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
                        Keys.onPressed: {
                        if (event.key === Qt.Key_Left) {
                        var stepLeft = root.isRtl ? 1 : -1
                        var nextLeft = root._findNextEnabledAction(index, stepLeft)
                        if (nextLeft >= 0) {
                        var prevAct = actionRepeater.itemAt(nextLeft)
                        if (prevAct) prevAct.focusAction()
                        }
                        event.accepted = true
                        } else if (event.key === Qt.Key_Right) {
                        var stepRight = root.isRtl ? -1 : 1
                        var nextRight = root._findNextEnabledAction(index, stepRight)
                        if (nextRight >= 0) {
                        var nextAct = actionRepeater.itemAt(nextRight)
                        if (nextAct) nextAct.focusAction()
                        }
                        event.accepted = true
                        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        hasKeyboardFocus = true
                        actMouse.forceActiveFocus(Qt.TabFocusReason)
                        root.actionClicked(index, actItem)
                        event.accepted = true
                        }
                        }
                        onClicked: {
                        isHovered = false
                        root.actionClicked(index, actItem)
                        }
                        }
                        }
                        }
                        }
                        // Заголовок в верхней строке (для small / centerAligned или при коллапсе medium/large)
                        readonly property bool showTopTitle: {
                        if (root.title === "") return false
                        if (root.variant === "small" || root.variant === "centerAligned") return true
                        return root.collapseRatio > 0.55
                        }
                        readonly property int leftTitleMargin: root.showNavigationIcon ? navButton.width : DaixToken.dp(16)
                        readonly property int rightTitleMargin: (root.actionCount > 0 ? actionsRow.width : 0) + DaixToken.dp(8)
                        readonly property int symmetricCenterMargin: Math.max(leftTitleMargin, rightTitleMargin)
                        Column {
                        visible: topRow.showTopTitle
                        opacity: {
                        if (root.variant === "small" || root.variant === "centerAligned") return 1.0
                        return Math.max(0.0, Math.min(1.0, (root.collapseRatio - 0.55) / 0.45))
                        }
                        anchors.verticalCenter: parent.verticalCenter
                        x: root.variant === "centerAligned"
                        ? topRow.symmetricCenterMargin
                        : (root.isRtl ? topRow.rightTitleMargin : topRow.leftTitleMargin)
                        width: root.variant === "centerAligned"
                        ? Math.max(0, parent.width - topRow.symmetricCenterMargin * 2)
                        : Math.max(0, parent.width - topRow.leftTitleMargin - topRow.rightTitleMargin)
                        spacing: DaixToken.dp(1)
                        Text {
                        width: parent.width
                        horizontalAlignment: root.variant === "centerAligned"
                        ? Text.AlignHCenter
                        : (root.isRtl ? Text.AlignRight : Text.AlignLeft)
                        text: root.title
                        color: root.contentColor
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.titleLarge.pixelSize
                        font.weight: root.isScrolledState
                        ? DaixType.titleLarge.emphasizedWeight
                        : DaixType.titleLarge.fontWeight
                        font.letterSpacing: root.isScrolledState
                        ? DaixType.titleLarge.emphasizedLetterSpacing
                        : DaixType.titleLarge.letterSpacing
                        elide: Text.ElideRight
                        }
                        Text {
                        visible: root.subtitle !== "" && root.variant !== "centerAligned"
                        width: parent.width
                        horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                        text: root.subtitle
                        color: root.subContentColor
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.bodyMedium.pixelSize
                        font.weight: DaixType.bodyMedium.fontWeight
                        font.letterSpacing: DaixType.bodyMedium.letterSpacing
                        elide: Text.ElideRight
                        }
                        }
                        }
                        // Нижняя расширенная строка заголовка для вариантов "medium" и "large"
                        readonly property bool isExpandedVariant: root.variant === "medium" || root.variant === "large"
                        readonly property bool showBottomTitle: root.isExpandedVariant && root.title !== "" && root.collapseRatio < 0.75
                        Column {
                        id: expandedTitleBlock
                        visible: root.showBottomTitle
                        opacity: Math.max(0.0, Math.min(1.0, 1.0 - root.collapseRatio / 0.75))
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: root.variant === "large" ? DaixToken.dp(24) : DaixToken.dp(18)
                        x: DaixToken.dp(16)
                        width: Math.max(0, parent.width - DaixToken.dp(32))
                        spacing: DaixToken.dp(4)
                        Text {
                        width: parent.width
                        horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                        text: root.title
                        color: root.contentColor
                        font.family: DaixType.bodyFamily
                        font.pixelSize: root.variant === "large"
                        ? DaixType.headlineMedium.pixelSize
                        : DaixType.headlineSmall.pixelSize
                        font.weight: root.variant === "large"
                        ? DaixType.headlineMedium.emphasizedWeight
                        : DaixType.headlineSmall.emphasizedWeight
                        font.letterSpacing: root.variant === "large"
                        ? DaixType.headlineMedium.emphasizedLetterSpacing
                        : DaixType.headlineSmall.emphasizedLetterSpacing
                        wrapMode: Text.WordWrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        }
                        Text {
                        visible: root.subtitle !== ""
                        width: parent.width
                        horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                        text: root.subtitle
                        color: root.subContentColor
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.bodyMedium.pixelSize
                        font.weight: DaixType.bodyMedium.fontWeight
                        font.letterSpacing: DaixType.bodyMedium.letterSpacing
                        elide: Text.ElideRight
                        }
                        }
                        // Опциональная нижняя разделительная линия
                        Rectangle {
                        visible: root.showBottomDivider || (root.isScrolledState && root.collapseRatio >= 0.99)
                        anchors.bottom: parent.bottom
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: DaixToken.dp(1)
                        color: DaixTheme.outlineVariant
                        }
                        }
