import QtQuick 2.12
import "../core"

Item {
    id: root

    // Значение счётчика или короткая метка; пустое значение -> малый бейдж (точка 6 dp)
    property string text: ""
    property int count: -1
    property int maxCount: 99
    property bool hideWhenZero: false
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    // Цвета и смещение при привязке к родительскому элементу
    property color containerColor: DaixTheme.error
    property color contentColor: DaixTheme.onError
    property int offsetX: 0
    property int offsetY: 0

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property string displayText: {
        if (root.count >= 0) {
            if (root.count === 0 && root.hideWhenZero && root.text === "") {
                return ""
            }
            if (root.count > root.maxCount) {
                return String(root.maxCount) + "+"
            }
            return String(root.count)
        }
        return root.text
    }

    readonly property bool isLarge: root.displayText !== ""
    readonly property bool isSuppressed: root.count === 0 && root.hideWhenZero && root.text === ""

    readonly property int smallDiameter: DaixToken.dp(6)
    readonly property int largeHeight: DaixToken.dp(16)
    readonly property int horizontalPadding: DaixToken.dp(4)

    readonly property int computedWidth: {
        if (!root.isLarge) return root.smallDiameter
        var rawW = labelText.implicitWidth + root.horizontalPadding * 2
        return Math.max(root.largeHeight, Math.round(rawW))
    }

    readonly property int computedHeight: {
        return root.isLarge ? root.largeHeight : root.smallDiameter
    }

    // Пружинный отклик при появлении и обновлении значения (M3E spatial overshoot)
    property real rawPop: (root.visible && !root.isSuppressed) ? 1.0 : 0.0
    property real fromPop: rawPop
    readonly property real springPop: DaixMotion.springProgress(
        rawPop,
        DaixMotion.active.spatialFast
    )
    readonly property real popFactor: root.reduceMotion
        ? ((root.visible && !root.isSuppressed) ? 1.0 : 0.0)
        : (fromPop + (((root.visible && !root.isSuppressed) ? 1.0 : 0.0) - fromPop) * springPop)

    readonly property string badgeStateKey: root.displayText + "|" + (root.isLarge ? "L" : "S") + "|" + String(root.visible)

    onBadgeStateKeyChanged: {
        if (root.reduceMotion) {
            fromPop = (root.visible && !root.isSuppressed) ? 1.0 : 0.0
            rawPop = fromPop
            return
        }
        fromPop = popFactor
        popAnim.stop()
        rawPop = 0.0
        popAnim.start()
    }

    NumberAnimation {
        id: popAnim
        target: root
        property: "rawPop"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.OutBack
        easing.overshoot: DaixMotion.active.spatialFast.overshoot
        onStopped: {
            root.fromPop = (root.visible && !root.isSuppressed) ? 1.0 : 0.0
        }
    }

    readonly property real clampedPop: Math.max(0.0, Math.min(1.15, root.popFactor))
    readonly property real badgeScale: 0.5 + 0.5 * clampedPop
    readonly property real badgeOpacity: (root.disabled ? DaixToken.disabledContentOpacity : 1.0)
        * Math.max(0.0, Math.min(1.0, root.popFactor))

    implicitWidth: root.computedWidth
    implicitHeight: root.computedHeight
    width: root.computedWidth
    height: root.computedHeight
    visible: !root.isSuppressed && (root.popFactor > 0.005 || (root.count < 0 && root.text === ""))

    Text {
        id: labelText
        visible: root.isLarge
        anchors.centerIn: parent
        text: root.displayText
        color: root.contentColor
        font.family: DaixType.bodyFamily
        font.pixelSize: DaixType.labelSmall.pixelSize
        font.weight: DaixType.labelSmall.emphasizedWeight
        font.letterSpacing: DaixType.labelSmall.emphasizedLetterSpacing
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    Rectangle {
        id: badgeBody
        anchors.fill: parent
        radius: height * 0.5
        color: root.containerColor
        opacity: root.badgeOpacity
        clip: true
        transform: [
            Scale {
                origin.x: badgeBody.width * 0.5
                origin.y: badgeBody.height * 0.5
                xScale: root.badgeScale
                yScale: root.badgeScale
            },
            Translate {
                x: root.isRtl ? -root.offsetX : root.offsetX
                y: root.offsetY
            }
        ]

        Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                easing.type: DaixMotion.active.effectsFast.easingType
            }
        }

        Text {
            visible: root.isLarge
            anchors.centerIn: parent
            width: Math.max(0, parent.width - root.horizontalPadding * 2)
            text: root.displayText
            color: root.contentColor
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.labelSmall.pixelSize
            font.weight: DaixType.labelSmall.emphasizedWeight
            font.letterSpacing: DaixType.labelSmall.emphasizedLetterSpacing
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }
    }
}