import QtQuick 2.12
import "../core"
import "../core/DaixMaterialShapes.js" as Shapes

Item {
    id: root

    property bool running: true
    property bool contained: false
    property bool reduceMotion: DaixMotion.reduceMotion
    // По спеке M3E: общий диаметр 48 dp, фигура внутри ~38 dp (или 48 dp если !contained)
    property int indicatorSize: DaixToken.dp(48)
    property color color: DaixTheme.primary
    property color containerColor: DaixTheme.surfaceContainerHighest

    // Каноническая последовательность из 7 фигур M3E Loading Indicator
    readonly property var m3eShapes: [
        "SoftBurst",
        "Cookie9Sided",
        "Pentagon",
        "Pill",
        "Sunny",
        "Cookie4Sided",
        "Oval"
    ]

    // Длительность одного морф-шага (мс) — канон M3E ~650 мс
    property int morphStepDuration: Math.max(550, DaixMotion.duration(DaixMotion.active.spatialDefault))

    property int shapeIndex: 0
    property real rawMorphProgress: 0.0
    property real continuousSpin: 0.0

    readonly property int nextShapeIndex: (shapeIndex + 1) % m3eShapes.length
    readonly property string currentShapeName: m3eShapes[shapeIndex]
    readonly property string nextShapeName: m3eShapes[nextShapeIndex]
    readonly property real springMorphProgress: DaixMotion.springProgress(
        rawMorphProgress,
        DaixMotion.active.spatialDefault
    )

    // Внутренний размер фигуры (38/48 от контейнера при contained: true)
    readonly property int activeShapeSize: root.contained
        ? Math.round(root.indicatorSize * 0.79)
        : root.indicatorSize

    implicitWidth: root.indicatorSize
    implicitHeight: root.indicatorSize
    visible: root.running || opacity > 0.0

    opacity: root.running ? 1.0 : 0.0
    Behavior on opacity {
        NumberAnimation {
            duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
            easing.type: DaixMotion.active.effectsFast.easingType
        }
    }

    onRunningChanged: {
        if (root.running && !root.reduceMotion) {
            stepAnim.restart()
        } else {
            stepAnim.stop()
            if (root.reduceMotion) rawMorphProgress = 1.0
        }
    }

    onReduceMotionChanged: {
        if (root.reduceMotion) {
            stepAnim.stop()
            rawMorphProgress = 1.0
            shapeCanvas.requestPaint()
        } else if (root.running) {
            stepAnim.restart()
        }
    }

    Component.onCompleted: {
        if (root.running && !root.reduceMotion) {
            stepAnim.start()
        }
    }

    // Драйвер морф-шага (упругая пружина M3E без искажения масштаба)
    NumberAnimation {
        id: stepAnim
        target: root
        property: "rawMorphProgress"
        from: 0.0
        to: 1.0
        duration: Math.max(120, root.morphStepDuration)
        easing.type: Easing.Linear
        onFinished: {
            if (!root.running || root.reduceMotion) return
            root.shapeIndex = root.nextShapeIndex
            root.rawMorphProgress = 0.0
            stepAnim.start()
        }
    }

    // Непрерывное фоновое вращение на аппаратном аниматоре (360° за 4666 мс по спеке M3E)
    NumberAnimation {
        id: spinLoopAnim
        target: root
        property: "continuousSpin"
        from: 0.0
        to: 360.0
        duration: 4666
        loops: Animation.Infinite
        running: root.running && !root.reduceMotion
        easing.type: Easing.Linear
    }

    // Канонический круглый контейнер M3E (без пульсации и зума)
    Rectangle {
        id: containerBg
        visible: root.contained
        anchors.fill: parent
        radius: width * 0.5
        color: root.containerColor
    }

    // Аппаратно вращаемый Canvas: импульсный доворот +90° на каждый морф-шаг + фоновый spin
    Canvas {
        id: shapeCanvas
        anchors.centerIn: parent
        width: root.activeShapeSize
        height: root.activeShapeSize
        rotation: root.reduceMotion
            ? 0.0
            : ((root.continuousSpin + (root.shapeIndex + root.springMorphProgress) * 90.0) % 360.0)
        antialiasing: true

        property string sFrom: root.currentShapeName
        property string sTo: root.nextShapeName
        property real sProgress: root.springMorphProgress
        property color sColor: root.color

        onSFromChanged: requestPaint()
        onSToChanged: requestPaint()
        onSProgressChanged: requestPaint()
        onSColorChanged: requestPaint()
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (width <= 0 || height <= 0) return

            var pts = Shapes.morphPoints(sFrom, sTo, sProgress)
            if (!pts || pts.length === 0) return

            ctx.beginPath()
            for (var i = 0; i < pts.length; i++) {
                var px = pts[i][0] * width
                var py = pts[i][1] * height
                if (i === 0) {
                    ctx.moveTo(px, py)
                } else {
                    ctx.lineTo(px, py)
                }
            }
            ctx.closePath()
            ctx.fillStyle = sColor
            ctx.fill()
        }
    }
}
//DaixLoadingIndicator
