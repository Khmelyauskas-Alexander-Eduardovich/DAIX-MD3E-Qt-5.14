import QtQuick 2.12
import "../core"

Item {
    id: root

    // Диапазон, значение и режимы работы M3E
    property real from: 0.0
    property real to: 100.0
    property real value: 50.0
    property bool rangeMode: false
    property real fromValue: 20.0
    property real toValue: 80.0

    property real stepSize: 0.0
    property int steps: 0
    property int orientation: Qt.Horizontal
    property bool showTicks: false
    property bool showValueLabel: false
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    signal valueChangedByUser(real newValue)
    signal rangeChangedByUser(real newFrom, real newTo)
    signal sliderMoved(real currentVal)

    readonly property bool isVertical: root.orientation === Qt.Vertical
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property real effectiveStep: {
        if (root.stepSize > 0) return root.stepSize
        if (root.steps > 0) return (root.to - root.from) / root.steps
        return 0.0
    }

    function _clamp(val, minV, maxV) {
        return Math.max(minV, Math.min(maxV, val))
    }

    function _snapValue(rawVal) {
        var lo = Math.min(root.from, root.to)
        var hi = Math.max(root.from, root.to)
        var clamped = _clamp(rawVal, lo, hi)
        if (root.effectiveStep <= 0) return clamped
        var snapped = lo + Math.round((clamped - lo) / root.effectiveStep) * root.effectiveStep
        return _clamp(snapped, lo, hi)
    }

    function _fractionFor(val) {
        var span = root.to - root.from
        if (Math.abs(span) < 0.000001) return 0.0
        return _clamp((val - root.from) / span, 0.0, 1.0)
    }

    readonly property real valueFraction: _fractionFor(_snapValue(root.value))
    readonly property real fromFraction: _fractionFor(_snapValue(root.fromValue))
    readonly property real toFraction: _fractionFor(_snapValue(root.toValue))

    // Геометрия трека и ползунка по канонам Material 3 Expressive
    readonly property int trackThickness: DaixToken.dp(16)
    readonly property int trackGap: DaixToken.dp(6)
    readonly property int handleWidth: DaixToken.dp(6)
    readonly property int handleHeight: DaixToken.dp(44)
    readonly property int minTouchCross: DaixToken.dp(48)

    implicitWidth: root.isVertical
        ? Math.max(root.minTouchCross, DaixToken.dp(56) + (root.showValueLabel ? DaixToken.dp(44) : 0))
        : DaixToken.dp(240)
    implicitHeight: root.isVertical
        ? DaixToken.dp(240)
        : Math.max(root.minTouchCross, DaixToken.dp(56) + (root.showValueLabel ? DaixToken.dp(32) : 0))

    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    property bool activeDrag: false
    property int activeThumb: 1 // 0 = lower/from, 1 = single/upper/to
    property bool hasKeyboardFocus: false

    // По спеке M3E: при захвате ползунок сужается по толщине (6 dp -> 4 dp, scale ~0.67)
    property real activeHandleThicknessScale: (root.activeDrag && !root.disabled) ? 0.68 : 1.0
    Behavior on activeHandleThicknessScale {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 5.0
            damping: 0.42
            epsilon: 0.01
        }
    }

    function _posToFraction(px, py) {
        if (root.isVertical) {
            var usableH = Math.max(1, height - DaixToken.dp(24))
            var relY = _clamp(py - DaixToken.dp(12), 0, usableH)
            return 1.0 - (relY / usableH)
        }
        var usableW = Math.max(1, width - DaixToken.dp(24))
        var relX = _clamp(px - DaixToken.dp(12), 0, usableW)
        var frac = relX / usableW
        return root.isRtl ? (1.0 - frac) : frac
    }

    function _updateFromPointer(px, py, commit) {
        if (root.disabled) return
        var frac = _posToFraction(px, py)
        var rawVal = root.from + frac * (root.to - root.from)
        var snapped = _snapValue(rawVal)

        if (!root.rangeMode) {
            root.value = snapped
            root.sliderMoved(root.value)
            if (commit) root.valueChangedByUser(root.value)
            return
        }

        if (root.activeThumb === 0) {
            var newFrom = Math.min(snapped, _snapValue(root.toValue))
            root.fromValue = newFrom
            root.sliderMoved(newFrom)
            if (commit) root.rangeChangedByUser(root.fromValue, root.toValue)
        } else {
            var newTo = Math.max(snapped, _snapValue(root.fromValue))
            root.toValue = newTo
            root.sliderMoved(newTo)
            if (commit) root.rangeChangedByUser(root.fromValue, root.toValue)
        }
    }

    function _stepByKeyboard(direction) {
        if (root.disabled) return
        var delta = root.effectiveStep > 0 ? root.effectiveStep : (root.to - root.from) * 0.05
        var signedDelta = delta * direction

        if (!root.rangeMode) {
            var nextVal = _snapValue(root.value + signedDelta)
            root.value = nextVal
            root.sliderMoved(nextVal)
            root.valueChangedByUser(nextVal)
            return
        }

        if (root.activeThumb === 0) {
            var nextFrom = _snapValue(Math.min(root.fromValue + signedDelta, root.toValue))
            root.fromValue = nextFrom
            root.sliderMoved(nextFrom)
            root.rangeChangedByUser(root.fromValue, root.toValue)
        } else {
            var nextTo = _snapValue(Math.max(root.toValue + signedDelta, root.fromValue))
            root.toValue = nextTo
            root.sliderMoved(nextTo)
            root.rangeChangedByUser(root.fromValue, root.toValue)
        }
    }

    function _jumpToBoundary(isMax) {
        if (root.disabled) return
        var target = isMax ? root.to : root.from
        if (!root.rangeMode) {
            root.value = target
            root.sliderMoved(target)
            root.valueChangedByUser(target)
            return
        }
        if (root.activeThumb === 0) {
            root.fromValue = Math.min(target, root.toValue)
            root.rangeChangedByUser(root.fromValue, root.toValue)
        } else {
            root.toValue = Math.max(target, root.fromValue)
            root.rangeChangedByUser(root.fromValue, root.toValue)
        }
    }

    readonly property real trackStart: DaixToken.dp(12)
    readonly property real trackSpan: root.isVertical
        ? Math.max(1, height - DaixToken.dp(24))
        : Math.max(1, width - DaixToken.dp(24))
    readonly property real trackEnd: trackStart + trackSpan

    function _coordForFraction(frac) {
        if (root.isVertical) {
            return trackStart + (1.0 - frac) * trackSpan
        }
        var f = root.isRtl ? (1.0 - frac) : frac
        return trackStart + f * trackSpan
    }

    readonly property real primaryCoord: _coordForFraction(root.valueFraction)
    readonly property real rangeStartCoord: _coordForFraction(root.fromFraction)
    readonly property real rangeEndCoord: _coordForFraction(root.toFraction)

    readonly property int tickCount: (root.showTicks && root.effectiveStep > 0)
        ? Math.min(64, Math.floor((Math.abs(root.to - root.from) / root.effectiveStep)) + 1)
        : 0

    // Фокус-ринг M3E (только при клавиатурной навигации)
    Rectangle {
        visible: sliderMouse.activeFocus && root.hasKeyboardFocus && !root.activeDrag && !root.disabled
        x: -DaixToken.dp(5)
        y: -DaixToken.dp(5)
        width: parent.width + DaixToken.dp(10)
        height: parent.height + DaixToken.dp(10)
        radius: DaixToken.radiusLg + DaixToken.dp(5)
        color: "transparent"
        border.width: DaixToken.dp(3)
        border.color: DaixTheme.secondary
    }

    // ==================== ГОРИЗОНТАЛЬНЫЙ СЛАЙДЕР M3E ====================
    Item {
        id: hHost
        visible: !root.isVertical
        anchors.fill: parent

        readonly property real centerY: root.showValueLabel
            ? (parent.height - DaixToken.dp(26))
            : (parent.height * 0.5)

        readonly property real loX: Math.min(root.rangeStartCoord, root.rangeEndCoord)
        readonly property real hiX: Math.max(root.rangeStartCoord, root.rangeEndCoord)

        // 1. Левый неактивный сегмент трека (с настоящим прозрачным разрывом trackGap!)
        Rectangle {
            visible: (!root.rangeMode && root.isRtl && (root.primaryCoord - root.trackGap > root.trackStart))
                  || (root.rangeMode && (hHost.loX - root.trackGap > root.trackStart))
            x: root.trackStart
            y: hHost.centerY - root.trackThickness * 0.5
            width: root.rangeMode
                ? Math.max(0, (hHost.loX - root.trackGap) - root.trackStart)
                : Math.max(0, (root.primaryCoord - root.trackGap) - root.trackStart)
            height: root.trackThickness
            radius: root.trackThickness * 0.5
            color: DaixTheme.secondaryContainer
        }

        // 2. Правый неактивный сегмент трека (с настоящим прозрачным разрывом trackGap!)
        Rectangle {
            visible: (!root.rangeMode && !root.isRtl && (root.trackEnd > root.primaryCoord + root.trackGap))
                  || (root.rangeMode && (root.trackEnd > hHost.hiX + root.trackGap))
            x: root.rangeMode
                ? Math.min(root.trackEnd, hHost.hiX + root.trackGap)
                : Math.min(root.trackEnd, root.primaryCoord + root.trackGap)
            y: hHost.centerY - root.trackThickness * 0.5
            width: Math.max(0, root.trackEnd - x)
            height: root.trackThickness
            radius: root.trackThickness * 0.5
            color: DaixTheme.secondaryContainer
        }

        // 3. Активный участок трека (одиночный режим)
        Rectangle {
            visible: !root.rangeMode
            x: root.isRtl ? Math.min(root.trackEnd, root.primaryCoord + root.trackGap) : root.trackStart
            y: hHost.centerY - root.trackThickness * 0.5
            width: root.isRtl
            ? Math.max(0, root.trackEnd - (root.primaryCoord + root.trackGap))
            : Math.max(0, (root.primaryCoord - root.trackGap) - root.trackStart)
            height: root.trackThickness
            radius: root.trackThickness * 0.5
            color: DaixTheme.primary
            }
            // 4. Активный участок трека (диапазонный режим)
            Rectangle {
            visible: root.rangeMode && (hHost.hiX - hHost.loX > root.trackGap * 2)
            x: hHost.loX + root.trackGap
            y: hHost.centerY - root.trackThickness * 0.5
            width: Math.max(0, (hHost.hiX - hHost.loX) - root.trackGap * 2)
            height: root.trackThickness
            radius: root.trackThickness * 0.5
            color: DaixTheme.primary
            }
            // Конечный стоп-индикатор M3E (4x4 dp точка на краю неактивного трека)
            Rectangle {
            visible: !root.rangeMode && root.valueFraction < 0.96
            x: root.isRtl ? (root.trackStart + DaixToken.dp(4)) : (root.trackEnd - width - DaixToken.dp(4))
            y: hHost.centerY - width * 0.5
            width: DaixToken.dp(4)
            height: DaixToken.dp(4)
            radius: DaixToken.dp(2)
            color: DaixTheme.primary
            }
            // Насечки дискретных шагов
            Repeater {
            model: root.tickCount
            delegate: Rectangle {
            readonly property real tickVal: Math.min(root.from, root.to) + index * root.effectiveStep
            readonly property real tickFrac: root._fractionFor(tickVal)
            readonly property real tickX: root._coordForFraction(tickFrac)
            readonly property bool nearThumb: root.rangeMode
            ? (Math.abs(tickX - hHost.loX) < root.trackGap || Math.abs(tickX - hHost.hiX) < root.trackGap)
            : (Math.abs(tickX - root.primaryCoord) < root.trackGap)
            readonly property bool isActiveTick: {
            if (!root.rangeMode) {
            return root.isRtl ? (tickX >= root.primaryCoord) : (tickX <= root.primaryCoord)
            }
            return tickX >= hHost.loX && tickX <= hHost.hiX
            }
            visible: !nearThumb
            x: tickX - width * 0.5
            y: hHost.centerY - DaixToken.dp(2)
            width: DaixToken.dp(4)
            height: DaixToken.dp(4)
            radius: DaixToken.dp(2)
            color: isActiveTick ? DaixTheme.onPrimary : DaixTheme.primary
            opacity: 0.85
            }
            }
            // Ползунок (одиночный или верхний) — сужается по толщине при захвате!
            Rectangle {
            id: hThumbPrimary
            x: (root.rangeMode ? root.rangeEndCoord : root.primaryCoord) - width * 0.5
            y: hHost.centerY - height * 0.5
            width: root.handleWidth
            height: root.handleHeight
            radius: width * 0.5
            color: DaixTheme.primary
            transform: Scale {
            origin.x: hThumbPrimary.width * 0.5
            origin.y: hThumbPrimary.height * 0.5
            xScale: root.activeThumb === 1 ? root.activeHandleThicknessScale : 1.0
            yScale: 1.0
            }
            }
            // Нижний ползунок для диапазонного режима
            Rectangle {
            id: hThumbStart
            visible: root.rangeMode
            x: root.rangeStartCoord - width * 0.5
            y: hHost.centerY - height * 0.5
            width: root.handleWidth
            height: root.handleHeight
            radius: width * 0.5
            color: DaixTheme.primary
            transform: Scale {
            origin.x: hThumbStart.width * 0.5
            origin.y: hThumbStart.height * 0.5
            xScale: root.activeThumb === 0 ? root.activeHandleThicknessScale : 1.0
            yScale: 1.0
            }
            }
            // Всплывающая таблетка значения M3E над активным ползунком
            Rectangle {
            id: hValueBadge
            visible: root.showValueLabel
            readonly property real anchorX: root.rangeMode
            ? (root.activeThumb === 0 ? root.rangeStartCoord : root.rangeEndCoord)
            : root.primaryCoord
            x: root._clamp(anchorX - width * 0.5, 0, Math.max(0, parent.width - width))
            y: Math.max(0, hHost.centerY - root.handleHeight * 0.5 - height - DaixToken.dp(6))
            width: Math.max(DaixToken.dp(36), hBadgeText.implicitWidth + DaixToken.dp(14))
            height: DaixToken.dp(24)
            radius: height * 0.5
            color: DaixTheme.inverseSurface
            Text {
            id: hBadgeText
            anchors.centerIn: parent
            text: root.rangeMode
            ? String(Math.round((root.activeThumb === 0 ? root.fromValue : root.toValue) * 100) / 100)
            : String(Math.round(root.value * 100) / 100)
            color: DaixTheme.inverseOnSurface
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.labelMedium.pixelSize
            font.weight: DaixType.labelMedium.emphasizedWeight
            }
            }
            }
            // ==================== ВЕРТИКАЛЬНЫЙ СЛАЙДЕР M3E ====================
            Item {
            id: vHost
            visible: root.isVertical
            anchors.fill: parent
            readonly property real centerX: parent.width * 0.5
            readonly property real topY: Math.min(root.rangeStartCoord, root.rangeEndCoord)
            readonly property real botY: Math.max(root.rangeStartCoord, root.rangeEndCoord)
            // Верхний неактивный сегмент (с прозрачным разрывом trackGap)
            Rectangle {
            visible: (!root.rangeMode && (root.primaryCoord - root.trackGap > root.trackStart))
            || (root.rangeMode && (vHost.topY - root.trackGap > root.trackStart))
            x: vHost.centerX - root.trackThickness * 0.5
            y: root.trackStart
            width: root.trackThickness
            height: root.rangeMode
            ? Math.max(0, (vHost.topY - root.trackGap) - root.trackStart)
            : Math.max(0, (root.primaryCoord - root.trackGap) - root.trackStart)
            radius: root.trackThickness * 0.5
            color: DaixTheme.secondaryContainer
            }
            // Нижний неактивный сегмент (в rangeMode)
            Rectangle {
            visible: root.rangeMode && (root.trackEnd > vHost.botY + root.trackGap)
            x: vHost.centerX - root.trackThickness * 0.5
            y: Math.min(root.trackEnd, vHost.botY + root.trackGap)
            width: root.trackThickness
            height: Math.max(0, root.trackEnd - y)
            radius: root.trackThickness * 0.5
            color: DaixTheme.secondaryContainer
            }
            // Активный сегмент (одиночный)
            Rectangle {
            visible: !root.rangeMode && (root.trackEnd > root.primaryCoord + root.trackGap)
            x: vHost.centerX - root.trackThickness * 0.5
            y: Math.min(root.trackEnd, root.primaryCoord + root.trackGap)
            width: root.trackThickness
            height: Math.max(0, root.trackEnd - y)
            radius: root.trackThickness * 0.5
            color: DaixTheme.primary
            }
            // Активный сегмент (диапазонный)
            Rectangle {
            visible: root.rangeMode && (vHost.botY - vHost.topY > root.trackGap * 2)
            x: vHost.centerX - root.trackThickness * 0.5
            y: vHost.topY + root.trackGap
            width: root.trackThickness
            height: Math.max(0, (vHost.botY - vHost.topY) - root.trackGap * 2)
            radius: root.trackThickness * 0.5
            color: DaixTheme.primary
            }
            // Насечки дискретных шагов
            Repeater {
            model: root.tickCount
            delegate: Rectangle {
            readonly property real tickVal: Math.min(root.from, root.to) + index * root.effectiveStep
            readonly property real tickFrac: root._fractionFor(tickVal)
            readonly property real tickY: root._coordForFraction(tickFrac)
            readonly property bool nearThumb: root.rangeMode
            ? (Math.abs(tickY - vHost.topY) < root.trackGap || Math.abs(tickY - vHost.botY) < root.trackGap)
            : (Math.abs(tickY - root.primaryCoord) < root.trackGap)
            readonly property bool isActiveTick: root.rangeMode
            ? (tickY >= vHost.topY && tickY <= vHost.botY)
            : (tickY >= root.primaryCoord)
            visible: !nearThumb
            x: vHost.centerX - width * 0.5
            y: tickY - height * 0.5
            width: DaixToken.dp(4)
            height: DaixToken.dp(4)
            radius: DaixToken.dp(2)
            color: isActiveTick ? DaixTheme.onPrimary : DaixTheme.primary
            opacity: 0.85
            }
            }
            // Верхний / основной ползунок
            Rectangle {
            id: vThumbPrimary
            x: vHost.centerX - width * 0.5
            y: (root.rangeMode ? root.rangeEndCoord : root.primaryCoord) - height * 0.5
            width: root.handleHeight
            height: root.handleWidth
            radius: height * 0.5
            color: DaixTheme.primary
            transform: Scale {
            origin.x: vThumbPrimary.width * 0.5
            origin.y: vThumbPrimary.height * 0.5
            xScale: 1.0
            yScale: root.activeThumb === 1 ? root.activeHandleThicknessScale : 1.0
            }
            }
            // Нижний ползунок (rangeMode)
            Rectangle {
            id: vThumbStart
            visible: root.rangeMode
            x: vHost.centerX - width * 0.5
            y: root.rangeStartCoord - height * 0.5
            width: root.handleHeight
            height: root.handleWidth
            radius: height * 0.5
            color: DaixTheme.primary
            transform: Scale {
            origin.x: vThumbStart.width * 0.5
            origin.y: vThumbStart.height * 0.5
            xScale: 1.0
            yScale: root.activeThumb === 0 ? root.activeHandleThicknessScale : 1.0
            }
            }
            }
            MouseArea {
            id: sliderMouse
            anchors.fill: parent
            enabled: !root.disabled
            hoverEnabled: true
            Keys.onLeftPressed: {
            root.hasKeyboardFocus = true
            root._stepByKeyboard(root.isRtl ? 1 : -1)
            }
            Keys.onRightPressed: {
            root.hasKeyboardFocus = true
            root._stepByKeyboard(root.isRtl ? -1 : 1)
            }
            Keys.onDownPressed: {
            root.hasKeyboardFocus = true
            root._stepByKeyboard(-1)
            }
            Keys.onUpPressed: {
            root.hasKeyboardFocus = true
            root._stepByKeyboard(1)
            }
            onActiveFocusChanged: {
            if (!activeFocus) root.hasKeyboardFocus = false
            }
            onPressed: {
            root.hasKeyboardFocus = false
            root.activeDrag = true
            if (root.rangeMode) {
            var frac = root._posToFraction(mouse.x, mouse.y)
            var distFrom = Math.abs(frac - root.fromFraction)
            var distTo = Math.abs(frac - root.toFraction)
            root.activeThumb = distFrom < distTo ? 0 : 1
            } else {
            root.activeThumb = 1
            }
            root._updateFromPointer(mouse.x, mouse.y, false)
            }
            onPositionChanged: {
            if (pressed && root.activeDrag) {
            root._updateFromPointer(mouse.x, mouse.y, false)
            }
            }
            onReleased: {
            root._updateFromPointer(mouse.x, mouse.y, true)
            root.activeDrag = false
            }
            onCanceled: {
            root.activeDrag = false
            }
            }
            }
