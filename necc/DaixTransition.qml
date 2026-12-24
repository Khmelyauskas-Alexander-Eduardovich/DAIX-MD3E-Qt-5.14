import QtQuick 2.12
import "../core"

Item {
    id: root

    // Официальные паттерны переходов Google Material 3 Motion:
    // "sharedAxisX" | "sharedAxisY" | "sharedAxisZ" | "fadeThrough" | "containerTransform" | "fade"
    property string pattern: "fadeThrough"
    property bool forward: true
    property bool active: true
    property bool reduceMotion: DaixMotion.reduceMotion

    default property alias content: contentHost.data

    signal transitionStarted()
    signal transitionFinished()

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int dirSign: (root.forward ? 1 : -1) * (root.isRtl && root.pattern === "sharedAxisX" ? -1 : 1)
    readonly property real slideDistance: DaixToken.dp(30) // Официальная дистанция Shared Axis M3 = 30 dp

    property real progress: root.active ? 1.0 : 0.0

    function playEnter(isForward) {
        if (isForward !== undefined) root.forward = isForward
        if (root.reduceMotion) {
            enterAnim.stop()
            progress = 1.0
            root.transitionFinished()
            return
        }
        enterAnim.stop()
        progress = 0.0
        root.transitionStarted()
        enterAnim.start()
    }

    function playExit(isForward) {
        if (isForward !== undefined) root.forward = isForward
        if (root.reduceMotion) {
            exitAnim.stop()
            progress = 0.0
            root.transitionFinished()
            return
        }
        exitAnim.stop()
        progress = 1.0
        root.transitionStarted()
        exitAnim.start()
    }

    onActiveChanged: {
        if (root.active) playEnter(root.forward)
        else playExit(root.forward)
    }

    NumberAnimation {
        id: enterAnim
        target: root
        property: "progress"
        from: 0.0
        to: 1.0
        duration: root.pattern === "fade"
            ? DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
            : DaixMotion.duration(DaixMotion.active.spatialDefault)
        easing.type: Easing.OutCubic
        onStopped: root.transitionFinished()
    }

    NumberAnimation {
        id: exitAnim
        target: root
        property: "progress"
        from: 1.0
        to: 0.0
        duration: root.pattern === "fade"
            ? DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
            : Math.round(DaixMotion.duration(DaixMotion.active.spatialDefault) * 0.75)
        easing.type: Easing.InCubic
        onStopped: root.transitionFinished()
    }

    // Расчёт поэтапной прозрачности по спеке M3 (первые 30% fade-out, последние 70% fade-in)
    readonly property real phaseOpacity: {
        if (root.reduceMotion) return root.active ? 1.0 : 0.0
        if (root.pattern === "fade") return Math.max(0.0, Math.min(1.0, root.progress))
        return Math.max(0.0, Math.min(1.0, (root.progress - 0.30) / 0.70))
    }

    readonly property real phaseScale: {
        if (root.reduceMotion) return 1.0
        var t = Math.max(0.0, Math.min(1.0, root.progress))
        if (root.pattern === "fadeThrough") return 0.92 + 0.08 * t
        if (root.pattern === "sharedAxisZ") return root.forward ? (0.85 + 0.15 * t) : (1.10 - 0.10 * t)
        if (root.pattern === "containerTransform") return 0.88 + 0.12 * t
        if (root.pattern === "fade") return 0.85 + 0.15 * t
        return 1.0
    }

    readonly property real offsetX: {
        if (root.reduceMotion || root.pattern !== "sharedAxisX") return 0
        return root.slideDistance * root.dirSign * (1.0 - root.progress)
    }

    readonly property real offsetY: {
        if (root.reduceMotion || root.pattern !== "sharedAxisY") return 0
        return root.slideDistance * root.dirSign * (1.0 - root.progress)
    }

    visible: progress > 0.005 || root.active

    Item {
        id: contentHost
        anchors.fill: parent
        opacity: root.phaseOpacity
        transform: [
            Scale {
                origin.x: contentHost.width * 0.5
                origin.y: contentHost.height * 0.5
                xScale: root.phaseScale
                yScale: root.phaseScale
            },
            Translate {
                x: root.offsetX
                y: root.offsetY
            }
        ]
    }
}
