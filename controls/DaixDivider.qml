import QtQuick 2.12
import "../core"

Item {
    id: root

    // Ориентация ("horizontal" | "vertical"), отступы и цвет разделителя
    property string orientation: "horizontal"
    property int thickness: DaixToken.dp(1)
    property int insetStart: 0
    property int insetEnd: 0
    property int insetTop: 0
    property int insetBottom: 0
    property color color: DaixTheme.outlineVariant
    property bool reduceMotion: DaixMotion.reduceMotion

    readonly property bool isVertical: root.orientation === "vertical"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int effectiveLeftInset: isRtl ? root.insetEnd : root.insetStart
    readonly property int effectiveRightInset: isRtl ? root.insetStart : root.insetEnd

    implicitWidth: isVertical
        ? Math.max(DaixToken.dp(1), root.thickness + root.effectiveLeftInset + root.effectiveRightInset)
        : DaixToken.dp(120)

    implicitHeight: isVertical
        ? DaixToken.dp(120)
        : Math.max(DaixToken.dp(1), root.thickness + root.insetTop + root.insetBottom)

    Rectangle {
        id: line
        color: root.color

        x: root.isVertical
            ? root.effectiveLeftInset
            : root.effectiveLeftInset
        y: root.isVertical
            ? root.insetTop
            : root.insetTop

        width: root.isVertical
            ? Math.max(DaixToken.dp(1), root.thickness)
            : Math.max(0, root.width - root.effectiveLeftInset - root.effectiveRightInset)

        height: root.isVertical
            ? Math.max(0, root.height - root.insetTop - root.insetBottom)
            : Math.max(DaixToken.dp(1), root.thickness)

        Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                easing.type: DaixMotion.active.effectsFast.easingType
            }
        }
    }
}