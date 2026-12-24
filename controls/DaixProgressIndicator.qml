import QtQuick 2.12
import "../core"

Item {
    id: root

    // Вид ("linear" | "circular"), диапазон и режим работы M3E
    property string variant: "linear"
    property real from: 0.0
    property real to: 1.0
    property real value: 0.0
    property bool indeterminate: false
    property bool wavy: false // M3 Expressive Wavy indicator
    property bool showLabel: false
    property bool reduceMotion: DaixMotion.reduceMotion

    // Настройки размеров и геометрии по спекам M3 / M3E
    property int strokeWidth: DaixToken.dp(4)
    property int trackGap: DaixToken.dp(4)
    property int circularDiameter: DaixToken.dp(48)
    property real waveAmplitude: DaixToken.dp(2)
    property real waveWavelength: DaixToken.dp(20)

    signal progressCompleted()

    readonly property bool isCircular: root.variant === "circular"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property real clampedFraction: {
        var span = root.to - root.from
        if (Math.abs(span) < 0.000001) return 0.0
        var raw = (root.value - root.from) / span
        return Math.max(0.0, Math.min(1.0, raw))
    }

    readonly property int percentValue: Math.round(clampedFraction * 100)

    property real smoothedFraction: root.clampedFraction
    Behavior on smoothedFraction {
        enabled: !root.reduceMotion && !root.indeterminate
        NumberAnimation {
            duration: DaixMotion.duration(DaixMotion.active.spatialDefault)
            easing.type: Easing.OutCubic
        }
    }

    onClampedFractionChanged: {
        if (root.clampedFraction >= 1.0 - 0.0001 && !root.indeterminate) {
            root.progressCompleted()
        }
    }

    // Бегущий фазовый параметр для индетерминированного режима (1800 ms цикл M3) и волны M3E
    property real indetPhase: 0.0
    property real waveShift: 0.0

    NumberAnimation {
        id: indetLoopAnim
        target: root
        property: "indetPhase"
        from: 0.0
        to: 1.0
        duration: 1800
        loops: Animation.Infinite
        running: root.visible && root.indeterminate && !root.reduceMotion
        easing.type: Easing.Linear
    }

    NumberAnimation {
        id: waveLoopAnim
        target: root
        property: "waveShift"
        from: 0.0
        to: Math.PI * 2.0
        duration: 900
        loops: Animation.Infinite
        running: root.visible && root.wavy && !root.reduceMotion
        easing.type: Easing.Linear
    }

    // По спеке M3E: при wavy: true высота linear = 10 dp, диаметр circular = 52 dp
    readonly property int wavePad: root.wavy ? Math.ceil(root.waveAmplitude * 2) : 0
    readonly property int effectiveLinearH: root.strokeWidth + root.wavePad
    readonly property int effectiveCircularD: root.circularDiameter + root.wavePad

    implicitWidth: root.isCircular
        ? Math.max(DaixToken.dp(48), root.effectiveCircularD + (root.showLabel ? DaixToken.dp(16) : 0))
        : DaixToken.dp(240)
    implicitHeight: root.isCircular
        ? Math.max(DaixToken.dp(48), root.effectiveCircularD + (root.showLabel ? DaixToken.dp(20) : 0))
        : Math.max(root.effectiveLinearH + DaixToken.dp(8), root.showLabel ? DaixToken.dp(28) : DaixToken.dp(12))

    readonly property color activeColor: DaixTheme.primary
    readonly property color trackColor: DaixTheme.secondaryContainer

    // Линейный индикатор прогресса (M3 + M3E Wavy & Stop Indicator)
    Item {
        id: linearHost
        visible: !root.isCircular
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: root.showLabel ? -DaixToken.dp(6) : 0
        height: root.effectiveLinearH

        readonly property real effFrac: Math.max(0.0, Math.min(1.0, root.smoothedFraction))

        // Двухполосная кривая M3 Indeterminate Linear (Line 1 + Line 2)
        readonly property real p1: root.indetPhase
        readonly property real l1Head: root.reduceMotion ? 0.55 : Math.min(1.0, Math.pow(Math.min(1.0, p1 / 0.55), 0.7))
        readonly property real l1Tail: root.reduceMotion ? 0.15 : Math.max(0.0, Math.min(1.0, (p1 - 0.20) / 0.55))
        readonly property real l1Start: Math.min(l1Head, l1Tail)
        readonly property real l1Span: Math.max(0.0, l1Head - l1Tail)

        readonly property real p2: Math.max(0.0, (p1 - 0.45) / 0.55)
        readonly property real l2Head: root.reduceMotion ? 0.0 : Math.min(1.0, Math.pow(Math.min(1.0, p2 / 0.65), 0.8))
        readonly property real l2Tail: root.reduceMotion ? 0.0 : Math.max(0.0, Math.min(1.0, (p2 - 0.30) / 0.70))
        readonly property real l2Start: Math.min(l2Head, l2Tail)
        readonly property real l2Span: Math.max(0.0, l2Head - l2Tail)

        // Неактивный трек (secondaryContainer, зазор trackGap = 4 dp)
        Rectangle {
            visible: root.indeterminate || linearHost.effFrac < 0.999
            x: {
                if (root.indeterminate) return 0
                if (linearHost.effFrac <= 0.001) return 0
                var activeW = parent.width * linearHost.effFrac
                var gap = Math.min(root.trackGap, Math.max(0, (parent.width - activeW) * 0.5))
                if (root.isRtl) return 0
                return Math.min(parent.width, activeW + gap)
            }
            anchors.verticalCenter: parent.verticalCenter
            width: {
                if (root.indeterminate) return parent.width
                if (linearHost.effFrac <= 0.001) return parent.width
                var activeW = parent.width * linearHost.effFrac
                var gap = Math.min(root.trackGap, Math.max(0, (parent.width - activeW) * 0.5))
                return Math.max(0, parent.width - activeW - gap)
            }
            height: root.strokeWidth
            radius: height * 0.5
            color: root.trackColor
        }

        // Прямой индикатор: детерминированный или Indeterminate Line 1
        Rectangle {
            visible: !root.wavy && (root.indeterminate ? (linearHost.l1Span > 0.005) : (linearHost.effFrac > 0.001))
            x: {
                if (root.indeterminate) {
                    var segX = parent.width * linearHost.l1Start
                    return root.isRtl ? (parent.width - segX - width) : segX
                }
                if (root.isRtl) return parent.width - width
                return 0
            }
            anchors.verticalCenter: parent.verticalCenter
            width: root.indeterminate
                ? Math.max(root.strokeWidth, parent.width * linearHost.l1Span)
                : Math.max(root.strokeWidth, parent.width * linearHost.effFrac)
            height: root.strokeWidth
            radius: height * 0.5
            color: root.activeColor
        }

        // Прямой индикатор: Indeterminate Line 2 (вторая волна M3)
        Rectangle {
            visible: !root.wavy && root.indeterminate && linearHost.l2Span > 0.005
            x: {
                var segX = parent.width * linearHost.l2Start
                return root.isRtl ? (parent.width - segX - width) : segX
            }
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(root.strokeWidth, parent.width * linearHost.l2Span)
            height: root.strokeWidth
            radius: height * 0.5
            color: root.activeColor
        }

        // Волнистый активный индикатор M3 Expressive (wavy: true)
        Canvas {
            id: wavyLinearCanvas
            visible: root.wavy && (root.indeterminate ? (linearHost.l1Span > 0.005 || linearHost.l2Span > 0.005) : (linearHost.effFrac > 0.001))
            anchors.fill: parent
            antialiasing: true

            readonly property real fracVal: linearHost.effFrac
            readonly property real shiftVal: root.waveShift
            readonly property real phaseVal: root.indetPhase
            readonly property color colVal: root.activeColor

            onFracValChanged: requestPaint()
            onShiftValChanged: requestPaint()
            onPhaseValChanged: requestPaint()
            onColValChanged: requestPaint()
            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()

            function drawWaveSegment(ctx, sFrac, eFrac) {
                var lw = Math.max(2, root.strokeWidth)
                var halfLw = lw * 0.5
                var startX = width * sFrac
                var endX = width * eFrac
                if (root.isRtl) {
                    var tmp = width - endX
                    endX = width - startX
                    startX = tmp
                }
                startX = Math.max(halfLw, startX)
                endX = Math.min(width - halfLw, endX)
                if (endX <= startX + 1) return

                var midY = height * 0.5
                var amp = root.reduceMotion ? 0 : Math.min(root.waveAmplitude, Math.max(0, midY - halfLw))
                var wl = Math.max(8, root.waveWavelength)
                var dirSign = root.isRtl ? -1.0 : 1.0


                ctx.beginPath()
                for (var px = startX; px <= endX; px += 2) {
                    var angle = ((px / wl) * Math.PI * 2.0) + shiftVal * dirSign
                    var py = midY + Math.sin(angle) * amp
                    if (px === startX) ctx.moveTo(px, py)
                    else ctx.lineTo(px, py)
                }
                var endAngle = ((endX / wl) * Math.PI * 2.0) + shiftVal * dirSign
                ctx.lineTo(endX, midY + Math.sin(endAngle) * amp)
                ctx.stroke()
            }

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                if (width <= 0 || height <= 0) return

                ctx.strokeStyle = colVal
                ctx.lineWidth = Math.max(2, root.strokeWidth)
                ctx.lineCap = "round"
                ctx.lineJoin = "round"

                if (root.indeterminate) {
                    if (linearHost.l1Span > 0.005) {
                        drawWaveSegment(ctx, linearHost.l1Start, linearHost.l1Start + linearHost.l1Span)
                    }
                    if (linearHost.l2Span > 0.005) {
                        drawWaveSegment(ctx, linearHost.l2Start, linearHost.l2Start + linearHost.l2Span)
                    }
                } else {
                    drawWaveSegment(ctx, 0.0, fracVal)
                }
            }
        }

// Stop indicator (4x4 dp точка в конце трека по спеке M3E)
Rectangle {
visible: !root.indeterminate && linearHost.effFrac < 0.96
x: root.isRtl ? 0 : (parent.width - width)
anchors.verticalCenter: parent.verticalCenter
width: root.strokeWidth
height: root.strokeWidth
radius: width * 0.5
color: root.activeColor
}
}
// Круговой индикатор прогресса (M3 + M3E Wavy 52 dp & Gaps 4 dp)
Item {
id: circularHost
visible: root.isCircular
width: root.effectiveCircularD
height: root.effectiveCircularD
anchors.horizontalCenter: parent.horizontalCenter
anchors.verticalCenter: parent.verticalCenter
anchors.verticalCenterOffset: root.showLabel ? -DaixToken.dp(6) : 0
Canvas {
id: ringCanvas
anchors.fill: parent
antialiasing: true
readonly property real trackVal: root.smoothedFraction
readonly property real phaseVal: root.indetPhase
readonly property real shiftVal: root.waveShift
readonly property color aCol: root.activeColor
readonly property color tCol: root.trackColor
readonly property int swVal: root.strokeWidth
readonly property bool indetVal: root.indeterminate
readonly property bool wavyVal: root.wavy
onTrackValChanged: requestPaint()
onPhaseValChanged: requestPaint()
onShiftValChanged: requestPaint()
onAColChanged: requestPaint()
onTColChanged: requestPaint()
onSwValChanged: requestPaint()
onIndetValChanged: requestPaint()
onWavyValChanged: requestPaint()
onWidthChanged: requestPaint()
onHeightChanged: requestPaint()
Component.onCompleted: requestPaint()
function drawArcOrWave(ctx, cx, cy, baseR, startA, endA, isWave) {
if (!isWave || root.reduceMotion) {
ctx.beginPath()
ctx.arc(cx, cy, baseR, startA, endA)
ctx.stroke()
return
}
var amp = root.waveAmplitude * 0.85
var wavesCount = 8
var steps = Math.max(12, Math.round((endA - startA) * baseR / 2))
ctx.beginPath()
for (var i = 0; i <= steps; i++) {
var t = i / steps
var ang = startA + (endA - startA) * t
var r = baseR + Math.sin(ang * wavesCount - shiftVal) * amp
var px = cx + Math.cos(ang) * r
var py = cy + Math.sin(ang) * r
if (i === 0) ctx.moveTo(px, py)
else ctx.lineTo(px, py)
}
ctx.stroke()
}
onPaint: {
var ctx = getContext("2d")
ctx.reset()
var cx = width * 0.5
var cy = height * 0.5
var lw = Math.max(2, swVal)
var maxInset = lw * 0.5 + (wavyVal ? root.waveAmplitude : 0) + 1
var radius = Math.max(4, Math.min(cx, cy) - maxInset)
var twoPi = Math.PI * 2.0
ctx.lineWidth = lw
ctx.lineCap = "round"
if (indetVal) {
var gapRadIndet = Math.min(0.28, (root.trackGap + lw) / Math.max(1, radius))
var sweep = root.reduceMotion
? (twoPi * 0.25)
: (twoPi * (0.12 + 0.62 * (0.5 - 0.5 * Math.cos(phaseVal * twoPi))))
var startAngle = -Math.PI * 0.5 + phaseVal * twoPi * 2.0
var remS = startAngle + sweep + gapRadIndet
var remE = startAngle + twoPi - gapRadIndet
if (remE > remS + 0.05) {
ctx.strokeStyle = tCol
drawArcOrWave(ctx, cx, cy, radius, remS, remE, false)
}
ctx.strokeStyle = aCol
drawArcOrWave(ctx, cx, cy, radius, startAngle, startAngle + sweep, wavyVal)
return
}
var frac = Math.max(0.0, Math.min(1.0, trackVal))
var startBase = -Math.PI * 0.5
var activeSweep = twoPi * frac
var gapRad = Math.min(0.28, (root.trackGap + lw) / Math.max(1, radius))
if (frac < 0.999) {
var remStart = frac > 0.001 ? (startBase + activeSweep + gapRad) : startBase
var remEnd = startBase + twoPi - (frac > 0.001 ? gapRad : 0)
if (remEnd > remStart + 0.02) {
ctx.strokeStyle = tCol
drawArcOrWave(ctx, cx, cy, radius, remStart, remEnd, false)
}
}
if (frac > 0.001) {
ctx.strokeStyle = aCol
drawArcOrWave(ctx, cx, cy, radius, startBase, startBase + activeSweep, wavyVal)
}
}
}
}
// Опциональная текстовая подпись процента / статуса
Text {
visible: root.showLabel
anchors.horizontalCenter: parent.horizontalCenter
anchors.top: root.isCircular ? circularHost.bottom : linearHost.bottom
anchors.topMargin: DaixToken.dp(4)
text: root.indeterminate ? "…" : (root.percentValue + "%")
color: DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.labelMedium.pixelSize
font.weight: DaixType.labelMedium.emphasizedWeight
font.letterSpacing: DaixType.labelMedium.emphasizedLetterSpacing
}
}
