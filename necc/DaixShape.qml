import QtQuick 2.12
import "../core"
import "../core/DaixMaterialShapes.js" as Shapes

Item {
    id: root

    // Все 35 официальных фигур из DaixMaterialShapes.js (Shapes.SHAPE_NAMES):
    // "Circle" | "Square" | "Slanted" | "Arch" | "SemiCircle" | "Oval" | "Pill" |
    // "Triangle" | "Diamond" | "Pentagon" | "Gem" | "PixelCircle" | "PixelTriangle" |
    // "Sunny" | "VerySunny" | "Burst" | "SoftBurst" | "Cookie4Sided" | "Cookie6Sided" |
    // "Cookie7Sided" | "Cookie9Sided" | "Cookie12Sided" | "Clover4Leaf" | "Clover8Leaf" |
    // "Flower" | "Puffy" | "PuffyDiamond" | "Boom" | "SoftBoom" | "Ghostish" |
    // "Bun" | "ClamShell" | "Heart" | "Octagon" | "Scallop"
    property string shape: "SoftBurst"
    property color fillColor: DaixTheme.secondaryContainer
    property color borderColor: "transparent"
    property real borderWidth: 0
    property real shapeRotation: 0
    property bool reduceMotion: DaixMotion.reduceMotion

    default property alias content: centerSlot.data

    readonly property var shapeNames: Shapes.SHAPE_NAMES

    implicitWidth: DaixToken.dp(48)
    implicitHeight: DaixToken.dp(48)

    property string _prevShape: shape
    property string _currShape: shape
    property real morphT: 1.0

    onShapeChanged: {
        if (_currShape === shape) return
        _prevShape = _currShape
        _currShape = shape
        if (root.reduceMotion) {
            morphT = 1.0
            shapeCanvas.requestPaint()
            return
        }
        morphAnim.stop()
        morphT = 0.0
        morphAnim.start()
    }

    NumberAnimation {
        id: morphAnim
        target: root
        property: "morphT"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialDefault)
        easing.type: Easing.OutBack
        easing.overshoot: 1.25
    }

    onMorphTChanged: shapeCanvas.requestPaint()
    onFillColorChanged: shapeCanvas.requestPaint()
    onBorderColorChanged: shapeCanvas.requestPaint()
    onBorderWidthChanged: shapeCanvas.requestPaint()
    onShapeRotationChanged: shapeCanvas.requestPaint()
    onWidthChanged: shapeCanvas.requestPaint()
    onHeightChanged: shapeCanvas.requestPaint()

    Canvas {
        id: shapeCanvas
        anchors.fill: parent
        antialiasing: true
        smooth: true

        Component.onCompleted: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            if (width <= 0 || height <= 0) return

            var pts = Shapes.morphPoints(root._prevShape, root._currShape, root.morphT)
            if (!pts || pts.length === 0) return

            var inset = root.borderWidth * 0.5
            var drawW = Math.max(2, width - root.borderWidth)
            var drawH = Math.max(2, height - root.borderWidth)

            ctx.save()
            if (Math.abs(root.shapeRotation) > 0.01) {
                ctx.translate(width * 0.5, height * 0.5)
                ctx.rotate((root.shapeRotation * Math.PI) / 180.0)
                ctx.translate(-width * 0.5, -height * 0.5)
            }

            ctx.beginPath()
            for (var i = 0; i < pts.length; i++) {
                var px = inset + pts[i][0] * drawW
                var py = inset + pts[i][1] * drawH
                if (i === 0) ctx.moveTo(px, py)
                else ctx.lineTo(px, py)
            }
            ctx.closePath()

            if (root.fillColor.a > 0) {
                ctx.fillStyle = root.fillColor
                ctx.fill()
            }
            if (root.borderWidth > 0 && root.borderColor.a > 0) {
                ctx.lineWidth = root.borderWidth
                ctx.strokeStyle = root.borderColor
                ctx.stroke()
            }
            ctx.restore()
        }
    }

    Item {
        id: centerSlot
        anchors.centerIn: parent
        width: childrenRect.width
        height: childrenRect.height
    }
}
