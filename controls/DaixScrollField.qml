import QtQuick 2.12
import "../core"

Item {
    id: root

    // Источник значений: массив/модель values или числовой диапазон from..to с шагом step
    property var values: []
    property int fromValue: 0
    property int toValue: 0
    property int stepValue: 1
    property int selectedIndex: 0
    property bool wrapAround: false
    property bool snapToItem: true
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    property int itemHeight: DaixToken.dp(40)
    property int visibleRows: 3
    property int minTouchHeight: DaixToken.dp(48)

    signal valueSelected(int index, var value)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int rowsCount: Math.max(3, root.visibleRows % 2 === 1 ? root.visibleRows : root.visibleRows + 1)

    readonly property int totalCount: {
        if (root.values && root.values.length !== undefined && root.values.length > 0) {
            return root.values.length
        }
        if (root.values && root.values.count !== undefined && root.values.count > 0) {
            return root.values.count
        }
        if (root.stepValue > 0 && root.toValue >= root.fromValue) {
            return Math.floor((root.toValue - root.fromValue) / root.stepValue) + 1
        }
        return 0
    }

    readonly property var currentValue: _valueAt(root.selectedIndex)

    property real rawSel: 1.0
    readonly property real springSel: DaixMotion.springProgress(
        rawSel,
        DaixMotion.active.spatialFast
    )
    readonly property real centerScale: {
        if (root.reduceMotion || root.disabled) return 1.0
        return 0.94 + 0.06 * springSel
    }

    onSelectedIndexChanged: {
        if (root.totalCount <= 0) return
        var clamped = Math.max(0, Math.min(root.totalCount - 1, root.selectedIndex))
        if (clamped !== root.selectedIndex) {
            root.selectedIndex = clamped
            return
        }
        if (!drumFlick.dragging && !drumFlick.flicking) {
            _animateScrollTo(clamped * root.itemHeight)
        }
        if (!root.reduceMotion && !root.disabled) {
            selAnim.stop()
            rawSel = 0.0
            selAnim.start()
        }
        root.valueSelected(clamped, _valueAt(clamped))
    }

    NumberAnimation {
        id: selAnim
        target: root
        property: "rawSel"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.Linear
    }

    NumberAnimation {
        id: snapDrumAnim
        target: drumFlick
        property: "contentY"
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.OutCubic
    }

    function _animateScrollTo(targetY) {
        if (root.reduceMotion) {
            snapDrumAnim.stop()
            drumFlick.contentY = targetY
            return
        }
        snapDrumAnim.stop()
        snapDrumAnim.from = drumFlick.contentY
        snapDrumAnim.to = targetY
        snapDrumAnim.start()
    }

    implicitWidth: DaixToken.dp(96)
    implicitHeight: Math.max(root.minTouchHeight, root.rowsCount * root.itemHeight)
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    function _valueAt(idx) {
        if (idx < 0 || idx >= root.totalCount) return null
        if (root.values && root.values.length !== undefined && root.values.length > 0) {
            return root.values[idx]
        }
        if (root.values && typeof root.values.get === "function") {
            return root.values.get(idx)
        }
        return root.fromValue + idx * root.stepValue
    }

    function _labelAt(idx) {
        var v = _valueAt(idx)
        if (v === null || v === undefined) return ""
        return String(v)
    }

    function selectIndex(idx) {
        if (root.disabled || root.totalCount <= 0) return
        var target = idx
        if (root.wrapAround) {
            target = ((idx % root.totalCount) + root.totalCount) % root.totalCount
        } else {
            target = Math.max(0, Math.min(root.totalCount - 1, idx))
        }
        root.selectedIndex = target
        _animateScrollTo(target * root.itemHeight)
    }

    function _snapToNearest() {
        if (!root.snapToItem || root.totalCount <= 0 || root.itemHeight <= 0) return
        var rawIdx = Math.round(drumFlick.contentY / root.itemHeight)
        var clamped = Math.max(0, Math.min(root.totalCount - 1, rawIdx))
        _animateScrollTo(clamped * root.itemHeight)
        if (clamped !== root.selectedIndex) {
            root.selectedIndex = clamped
        }
    }

    Rectangle {
        id: drumFrame
        anchors.fill: parent
        radius: DaixToken.radiusMd
        color: DaixTheme.surfaceContainerLow
        border.width: DaixToken.dp(1)
        border.color: DaixTheme.outlineVariant
        clip: true
    }

    Rectangle {
        visible: drumMouse.hasKeyboardFocus && !root.disabled
        x: -DaixToken.dp(5)
        y: -DaixToken.dp(5)
        width: parent.width + DaixToken.dp(10)
        height: parent.height + DaixToken.dp(10)
        radius: DaixToken.radiusMd + DaixToken.dp(5)
        color: "transparent"
        border.width: DaixToken.dp(3)
        border.color: DaixTheme.secondary
    }

    Rectangle {
        id: centerBand
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: DaixToken.dp(4)
        anchors.verticalCenter: parent.verticalCenter
        height: root.itemHeight
        radius: DaixToken.radiusSm
        color: DaixTheme.secondaryContainer
        opacity: 0.75
    }

    Flickable {
        id: drumFlick
        anchors.fill: parent
        contentWidth: width
        contentHeight: Math.max(0, root.totalCount * root.itemHeight) + (root.rowsCount - 1) * root.itemHeight
        topMargin: (root.rowsCount - 1) * 0.5 * root.itemHeight
        bottomMargin: (root.rowsCount - 1) * 0.5 * root.itemHeight
        interactive: !root.disabled
        clip: true

        onMovementEnded: root._snapToNearest()
        onFlickEnded: root._snapToNearest()

        Column {
            id: drumColumn
            width: drumFlick.width

            Repeater {
                model: root.totalCount

                delegate: Item {
                    id: drumRow
                    width: drumColumn.width
                    height: root.itemHeight

                    readonly property real centerY: drumFlick.contentY + drumFlick.height * 0.5
                    readonly property real itemCenterY: y + height * 0.5
                    readonly property real distRatio: Math.min(1.0, Math.abs(centerY - itemCenterY) / Math.max(1, root.itemHeight * 1.5))
                    readonly property bool isCentered: distRatio < 0.35

                    Text {
                        anchors.centerIn: parent
                        width: Math.max(0, parent.width - DaixToken.dp(16))
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: root._labelAt(index)
                        color: drumRow.isCentered ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant
                        opacity: drumRow.isCentered ? 1.0 : (0.72 - 0.32 * drumRow.distRatio)
                        font.family: DaixType.bodyFamily
                        font.pixelSize: drumRow.isCentered ? DaixType.titleMedium.pixelSize : DaixType.bodyLarge.pixelSize
                        font.weight: drumRow.isCentered ? DaixType.titleMedium.emphasizedWeight : DaixType.bodyLarge.fontWeight
                        font.letterSpacing: drumRow.isCentered ? DaixType.titleMedium.emphasizedLetterSpacing : DaixType.bodyLarge.letterSpacing
                        elide: Text.ElideRight
                        transform: Scale {
                            origin.x: width * 0.5
                            origin.y: height * 0.5
                            xScale: drumRow.isCentered ? root.centerScale : (1.0 - 0.06 * drumRow.distRatio)
                            yScale: drumRow.isCentered ? root.centerScale : (1.0 - 0.06 * drumRow.distRatio)
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: !root.disabled
                        onClicked: root.selectIndex(index)
                    }
                }
            }
        }
    }

    MouseArea {
        id: drumMouse
        anchors.fill: parent
        enabled: !root.disabled
        hoverEnabled: true
        propagateComposedEvents: true
        property bool hasKeyboardFocus: false

        onActiveFocusChanged: if (!activeFocus) hasKeyboardFocus = false
        Keys.onUpPressed: {
            hasKeyboardFocus = true
            root.selectIndex(root.selectedIndex - 1)
        }
        Keys.onDownPressed: {
            hasKeyboardFocus = true
            root.selectIndex(root.selectedIndex + 1)
        }
        onWheel: {
if (wheel.angleDelta.y > 0) {
root.selectIndex(root.selectedIndex - 1)
} else if (wheel.angleDelta.y < 0) {
root.selectIndex(root.selectedIndex + 1)
}
}
onPressed: {
hasKeyboardFocus = false
mouse.accepted = false
}
}
}
