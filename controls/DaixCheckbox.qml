import QtQuick 2.12
import "../core"

Item {
    id: root

    // Состояния чекбокса (булево + трёхсостояние / indeterminate) M3 / M3E
    property bool checked: false
    property bool indeterminate: false
    property bool tristate: false
    property int checkState: {
        if (root.indeterminate) return Qt.PartiallyChecked
        return root.checked ? Qt.Checked : Qt.Unchecked
    }

    property bool error: false
    property bool disabled: false
    property string label: ""
    property string supportingText: ""
    property string checkedIcon: "✓"
    property string indeterminateIcon: "–"
    property bool reduceMotion: DaixMotion.reduceMotion

    signal toggled(bool checked)
    signal checkStateChangedByUser(int newCheckState, bool isChecked, bool isIndeterminate)
    signal clicked(bool checked)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool hasTextBlock: root.label !== "" || root.supportingText !== ""
    readonly property bool isActiveState: root.checked || root.indeterminate

    readonly property int boxSize: DaixToken.dp(18)
    readonly property int stateLayerSize: DaixToken.dp(40)
    readonly property int minTouchHeight: DaixToken.dp(48)

    property bool _syncingState: false

    onCheckStateChanged: {
        if (_syncingState) return
        _syncingState = true
        if (checkState === Qt.PartiallyChecked) {
            root.indeterminate = true
            root.checked = false
        } else if (checkState === Qt.Checked) {
            root.indeterminate = false
            root.checked = true
        } else {
            root.indeterminate = false
            root.checked = false
        }
        _syncingState = false
    }

    onCheckedChanged: {
        if (_syncingState) return
        _syncingState = true
        if (root.checked) {
            root.indeterminate = false
            root.checkState = Qt.Checked
        } else if (!root.indeterminate) {
            root.checkState = Qt.Unchecked
        }
        _syncingState = false
    }

    onIndeterminateChanged: {
        if (_syncingState) return
        _syncingState = true
        if (root.indeterminate) {
            root.checked = false
            root.checkState = Qt.PartiallyChecked
        } else {
            root.checkState = root.checked ? Qt.Checked : Qt.Unchecked
        }
        _syncingState = false
    }

    property bool pressedDown: false
    property real rawPulse: 1.0
    readonly property real springPulse: DaixMotion.springProgress(
        rawPulse,
        DaixMotion.active.spatialFast
    )
    readonly property real boxScale: {
        if (root.reduceMotion || root.disabled) return 1.0
        if (root.pressedDown) return 0.88
        return 0.88 + 0.12 * springPulse
    }

    onIsActiveStateChanged: {
        if (root.reduceMotion || root.disabled) {
            rawPulse = 1.0
            return
        }
        pulseAnim.stop()
        rawPulse = 0.0
        pulseAnim.start()
    }

    onPressedDownChanged: {
        if (root.reduceMotion || root.disabled) {
            rawPulse = 1.0
            return
        }
        if (!root.pressedDown) {
            pulseAnim.stop()
            rawPulse = 0.0
            pulseAnim.start()
        }
    }

    NumberAnimation {
        id: pulseAnim
        target: root
        property: "rawPulse"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.Linear
    }

    implicitWidth: root.hasTextBlock
        ? Math.max(DaixToken.dp(140), root.minTouchHeight + DaixToken.dp(24))
        : root.minTouchHeight
    implicitHeight: Math.max(
        root.minTouchHeight,
        root.hasTextBlock ? (textColumn.implicitHeight + DaixToken.dp(12)) : root.minTouchHeight
    )

    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    readonly property color activeFillColor: root.error ? DaixTheme.error : DaixTheme.primary
    readonly property color activeIconColor: root.error ? DaixTheme.onError : DaixTheme.onPrimary
    readonly property color inactiveBorderColor: {
        if (root.error) return DaixTheme.error
        if (boxMouse.isHovered && !root.disabled) return DaixTheme.onSurface
        return DaixTheme.onSurfaceVariant
    }
    readonly property color stateLayerColor: {
        if (root.error) return DaixTheme.error
        return root.isActiveState ? DaixTheme.primary : DaixTheme.onSurface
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

    function _cycleNextState() {
        if (root.disabled) return
        _syncingState = true
        if (root.tristate) {
            if (root.checkState === Qt.Unchecked) {
                root.checked = true
                root.indeterminate = false
                root.checkState = Qt.Checked
            } else if (root.checkState === Qt.Checked) {
                root.checked = false
                root.indeterminate = true
                root.checkState = Qt.PartiallyChecked
            } else {
                root.checked = false
                root.indeterminate = false
                root.checkState = Qt.Unchecked
            }
        } else {
            root.indeterminate = false
            root.checked = !root.checked
            root.checkState = root.checked ? Qt.Checked : Qt.Unchecked
        }
        _syncingState = false

        root.toggled(root.checked)
        root.checkStateChangedByUser(root.checkState, root.checked, root.indeterminate)
        root.clicked(root.checked)
    }

    Item {
        id: touchHost
        width: root.minTouchHeight
        height: root.minTouchHeight
        anchors.verticalCenter: parent.verticalCenter
        x: root.hasTextBlock
            ? (root.isRtl ? (parent.width - width) : 0)
            : (parent.width - width) * 0.5

        Rectangle {
            visible: boxMouse.hasKeyboardFocus && !root.pressedDown && !root.disabled
            x: (parent.width - root.stateLayerSize) * 0.5 - DaixToken.dp(5)
            y: (parent.height - root.stateLayerSize) * 0.5 - DaixToken.dp(5)
            width: root.stateLayerSize + DaixToken.dp(10)
            height: root.stateLayerSize + DaixToken.dp(10)
            radius: (root.stateLayerSize + DaixToken.dp(10)) * 0.5
            color: "transparent"
            border.width: DaixToken.dp(3)
            border.color: DaixTheme.secondary
        }

        Rectangle {
            x: (parent.width - root.stateLayerSize) * 0.5
            y: (parent.height - root.stateLayerSize) * 0.5
            width: root.stateLayerSize
            height: root.stateLayerSize
            radius: root.stateLayerSize * 0.5
            color: root.stateLayerColor
            opacity: {
                if (root.disabled) return 0.0
                if (root.pressedDown) return DaixToken.pressedOpacity
                if (boxMouse.isHovered) return DaixToken.hoverOpacity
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

        Rectangle {
            id: checkSquare
            x: (parent.width - root.boxSize) * 0.5
            y: (parent.height - root.boxSize) * 0.5
            width: root.boxSize
            height: root.boxSize
            radius: DaixToken.radiusXs
            color: root.isActiveState ? root.activeFillColor : "transparent"
            border.width: root.isActiveState ? 0 : DaixToken.dp(2)
            border.color: root.isActiveState ? "transparent" : root.inactiveBorderColor
            transform: Scale {
                origin.x: checkSquare.width * 0.5
                origin.y: checkSquare.height * 0.5
                xScale: root.boxScale
                yScale: root.boxScale
            }

            Behavior on color {
                enabled: !root.reduceMotion
                ColorAnimation {
                    duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                    easing.type: DaixMotion.active.effectsFast.easingType
                }
            }

            DaixIcon {
                anchors.centerIn: parent
                visible: root.isActiveState
                readonly property string activeGlyph: root.indeterminate ? root.indeterminateIcon : root.checkedIcon
                size: DaixToken.dp(14)
                source: root._isIconUrl(activeGlyph) ? activeGlyph : ""
                glyph: root._isIconUrl(activeGlyph) ? "" : activeGlyph
                color: root.activeIconColor
                reduceMotion: root.reduceMotion
            }
        }
    }

    Column {
        id: textColumn
        visible: root.hasTextBlock
        anchors.verticalCenter: parent.verticalCenter
        x: root.isRtl ? DaixToken.dp(4) : (root.minTouchHeight + DaixToken.dp(8))
        width: Math.max(0, parent.width - root.minTouchHeight - DaixToken.dp(12))
        spacing: DaixToken.dp(2)

        Text {
            visible: root.label !== ""
            width: parent.width
            horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
            text: root.label
            color: root.error ? DaixTheme.error : DaixTheme.onSurface
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.bodyLarge.pixelSize
            font.weight: root.isActiveState
                         ? DaixType.bodyLarge.emphasizedWeight
                         : DaixType.bodyLarge.fontWeight
                         font.letterSpacing: root.isActiveState
                         ? DaixType.bodyLarge.emphasizedLetterSpacing
                         : DaixType.bodyLarge.letterSpacing
                         elide: Text.ElideRight
                         }
                         Text {
                         visible: root.supportingText !== ""
                         width: parent.width
                         horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                         text: root.supportingText
                         color: root.error ? DaixTheme.error : DaixTheme.onSurfaceVariant
                         font.family: DaixType.bodyFamily
                         font.pixelSize: DaixType.bodyMedium.pixelSize
                         font.weight: DaixType.bodyMedium.fontWeight
                         font.letterSpacing: DaixType.bodyMedium.letterSpacing
                         wrapMode: Text.WordWrap
                         maximumLineCount: 2
                         elide: Text.ElideRight
                         }
                         }
                         MouseArea {
                         id: boxMouse
                         anchors.fill: parent
                         enabled: !root.disabled
                         hoverEnabled: true
                         property bool isHovered: false
                         property bool hasKeyboardFocus: false
                         onActiveFocusChanged: if (!activeFocus) hasKeyboardFocus = false
                         onEntered: isHovered = true
                         onExited: {
                         isHovered = false
                         root.pressedDown = false
                         }
                         onCanceled: {
                         isHovered = false
                         root.pressedDown = false
                         }
                         onPressed: {
                         hasKeyboardFocus = false
                         root.pressedDown = true
                         }
                         onReleased: root.pressedDown = false
                         onClicked: {
                         isHovered = false
                         root._cycleNextState()
                         }
                         Keys.onReturnPressed: {
                         hasKeyboardFocus = true
                         root._cycleNextState()
                         }
                         Keys.onSpacePressed: {
                         hasKeyboardFocus = true
                         root._cycleNextState()
                         }
                         }
                         }
