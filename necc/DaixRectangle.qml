import QtQuick 2.12
import QtQuick.Shapes 1.12
import "../core"

Item {
    id: root

    // Независимые радиусы всех 4 углов (M3E асимметричный морфинг)
    property real topLeftRadius: 0
    property real topRightRadius: 0
    property real bottomRightRadius: 0
    property real bottomLeftRadius: 0

    // Удобный шорткат, если все 4 угла одинаковые
    property real radius: -1

    property bool accelerate: false

    // Заливка, обводка и State Layer (hover / pressed по спеке M3)
    property color fillColor: "transparent"
    property color borderColor: "transparent"
    property real borderWidth: borderColor === "transparent" ? 0 : DaixToken.dp(1)

    property color stateLayerColor: DaixTheme.onSurface
    property real stateLayerOpacity: 0.0

    readonly property real _effTL: radius >= 0 ? radius : topLeftRadius
    readonly property real _effTR: radius >= 0 ? radius : topRightRadius
    readonly property real _effBR: radius >= 0 ? radius : bottomRightRadius
    readonly property real _effBL: radius >= 0 ? radius : bottomLeftRadius

    // Геометрия основной поверхности на уровне Item (Qt 5.12 Shapes видит root.*)
    readonly property real _inset: borderWidth > 0 ? borderWidth * 0.5 : 0.0
    readonly property real _l: _inset
    readonly property real _t: _inset
    readonly property real _r: Math.max(_l, width - _inset)
    readonly property real _b: Math.max(_t, height - _inset)
    readonly property real _maxR: Math.max(0, Math.min((_r - _l) * 0.5, (_b - _t) * 0.5))

    readonly property real _tl: Math.max(0, Math.min(_effTL, _maxR))
    readonly property real _tr: Math.max(0, Math.min(_effTR, _maxR))
    readonly property real _br: Math.max(0, Math.min(_effBR, _maxR))
    readonly property real _bl: Math.max(0, Math.min(_effBL, _maxR))

    // Геометрия State Layer (полный размер без inset)
    readonly property real _sMaxR: Math.max(0, Math.min(width * 0.5, height * 0.5))
    readonly property real _sTL: Math.max(0, Math.min(_effTL, _sMaxR))
    readonly property real _sTR: Math.max(0, Math.min(_effTR, _sMaxR))
    readonly property real _sBR: Math.max(0, Math.min(_effBR, _sMaxR))
    readonly property real _sBL: Math.max(0, Math.min(_effBL, _sMaxR))

    // 1. Основная поверхность (заливка + обводка)
    Shape {
        id: baseShape
        anchors.fill: parent
        visible: root.width > 0 && root.height > 0
        antialiasing: true
        smooth: true
        layer.enabled: true
        layer.smooth: true
        layer.samples: 4

        ShapePath {
            fillColor: root.fillColor
            strokeColor: root.borderWidth > 0 ? root.borderColor : "transparent"
            strokeWidth: root.borderWidth
            joinStyle: ShapePath.RoundJoin

            startX: root._l + root._tl
            startY: root._t

            PathLine { x: root._r - root._tr; y: root._t }
            PathArc {
                x: root._r; y: root._t + root._tr
                radiusX: root._tr; radiusY: root._tr
                useLargeArc: false
            }

            PathLine { x: root._r; y: root._b - root._br }
            PathArc {
                x: root._r - root._br; y: root._b
                radiusX: root._br; radiusY: root._br
                useLargeArc: false
            }

            PathLine { x: root._l + root._bl; y: root._b }
            PathArc {
                x: root._l; y: root._b - root._bl
                radiusX: root._bl; radiusY: root._bl
                useLargeArc: false
            }

            PathLine { x: root._l; y: root._t + root._tl }
            PathArc {
                x: root._l + root._tl; y: root._t
                radiusX: root._tl; radiusY: root._tl
                useLargeArc: false
            }
        }
    }

    // 2. Аппаратный State Layer поверх (hover 0.08 / pressed 0.10) без перерисовки основного пути
    Shape {
        id: stateShape
        anchors.fill: parent
        visible: root.stateLayerOpacity > 0.001 && root.width > 0 && root.height > 0
        opacity: root.stateLayerOpacity
        antialiasing: true
        smooth: true

        ShapePath {
            fillColor: root.stateLayerColor
            strokeColor: "transparent"
            strokeWidth: 0

            startX: root._sTL; startY: 0
            PathLine { x: root.width - root._sTR; y: 0 }
            PathArc { x: root.width; y: root._sTR; radiusX: root._sTR; radiusY: root._sTR }
            PathLine { x: root.width; y: root.height - root._sBR }
            PathArc { x: root.width - root._sBR; y: root.height; radiusX: root._sBR; radiusY: root._sBR }
            PathLine { x: root._sBL; y: root.height }
            PathArc { x: 0; y: root.height - root._sBL; radiusX: root._sBL; radiusY: root._sBL }
            PathLine { x: 0; y: root._sTL }
            PathArc { x: root._sTL; y: 0; radiusX: root._sTL; radiusY: root._sTL }
        }
    }
}
