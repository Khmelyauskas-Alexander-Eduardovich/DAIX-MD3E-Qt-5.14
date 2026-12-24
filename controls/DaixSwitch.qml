import QtQuick 2.12
import "../core"

Item {
    id: root

    // Состояние и конфигурация переключателя M3 / M3E
    property bool checked: false
    property bool disabled: false
    property bool showIcons: true
    property string checkedIcon: "✓"
    property string uncheckedIcon: ""
    property string label: ""
    property string supportingText: ""
    property bool reduceMotion: DaixMotion.reduceMotion

    signal toggled(bool checked)
    signal clicked(bool checked)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool hasTextBlock: root.label !== "" || root.supportingText !== ""

    // Геометрия трека и ручки по канонам M3 + M3E (52x32 dp трек, 16/24/28 dp ручка)
    readonly property int trackWidth: DaixToken.dp(52)
    readonly property int trackHeight: DaixToken.dp(32)
    readonly property int minTouchHeight: DaixToken.dp(48)

    // Пружинный прогресс переключения (0.0 = off, 1.0 = on)
    property real rawSwitch: root.checked ? 1.0 : 0.0
    property real fromSwitch: rawSwitch
    readonly property real springSwitch: DaixMotion.springProgress(
        rawSwitch,
        DaixMotion.active.spatialFast
    )
    readonly property real switchProgress: root.reduceMotion
        ? (root.checked ? 1.0 : 0.0)
        : (fromSwitch + ((root.checked ? 1.0 : 0.0) - fromSwitch) * springSwitch)

    onCheckedChanged: {
        if (root.reduceMotion) {
            fromSwitch = root.checked ? 1.0 : 0.0
            rawSwitch = root.checked ? 1.0 : 0.0
            return
        }
        fromSwitch = switchProgress
        switchAnim.stop()
        rawSwitch = 0.0
        switchAnim.start()
    }

    NumberAnimation {
        id: switchAnim
        target: root
        property: "rawSwitch"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.Linear
        onStopped: {
            root.fromSwitch = root.checked ? 1.0 : 0.0
        }
    }

    // Пружинное расширение ручки при нажатии (до 28 dp по спеке M3)
    property bool pressedDown: false
    property real pressStretch: (root.pressedDown && !root.disabled) ? 1.0 : 0.0
    Behavior on pressStretch {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 5.0
            damping: 0.42
            epsilon: 0.01
        }
    }

    implicitWidth: root.hasTextBlock
        ? Math.max(DaixToken.dp(160), root.trackWidth + DaixToken.dp(48))
        : Math.max(DaixToken.dp(56), root.trackWidth + DaixToken.dp(8))
    implicitHeight: Math.max(
        root.minTouchHeight,
        root.hasTextBlock ? (textColumn.implicitHeight + DaixToken.dp(12)) : root.minTouchHeight
    )

    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    // Цвета состояний M3 + M3E
    readonly property color trackColor: {
        if (root.checked) return DaixTheme.primary
        return DaixTheme.darkMode ? DaixTheme.surfaceContainerHighest : DaixTheme.surfaceContainerHigh
    }

    readonly property color trackBorderColor: {
        if (root.checked) return DaixTheme.primary
        return DaixTheme.outline
    }

    readonly property int trackBorderWidth: root.checked ? 0 : DaixToken.dp(2)

    readonly property color thumbColor: {
        if (root.checked) return DaixTheme.onPrimary
        if (root.pressedDown) return DaixTheme.onSurfaceVariant
        return DaixTheme.outline
    }

    readonly property color thumbIconColor: {
        if (root.checked) return DaixTheme.primary
        return DaixTheme.surfaceContainerHighest
    }

    // Размер и положение ручки (thumb)
    readonly property real baseThumbDiameter: {
        var offSize = (root.showIcons && root.uncheckedIcon !== "") ? DaixToken.dp(24) : DaixToken.dp(16)
        var onSize = root.showIcons ? DaixToken.dp(24) : DaixToken.dp(20)
        return offSize + (onSize - offSize) * Math.max(0.0, Math.min(1.12, root.switchProgress))
    }

    readonly property real thumbWidth: baseThumbDiameter + DaixToken.dp(6) * root.pressStretch
    readonly property real thumbHeight: Math.max(DaixToken.dp(12), baseThumbDiameter - DaixToken.dp(2) * root.pressStretch)

    readonly property real travelMinX: {
        var inset = root.checked ? DaixToken.dp(4) : (DaixToken.dp(14) - thumbWidth * 0.5)
        return Math.max(DaixToken.dp(2), inset)
    }

    readonly property real travelMaxX: {
        var rightInset = root.checked ? DaixToken.dp(4) : (DaixToken.dp(14) - thumbWidth * 0.5)
        return Math.max(travelMinX, root.trackWidth - thumbWidth - Math.max(DaixToken.dp(2), rightInset))
    }

    readonly property real logicalThumbX: travelMinX + (travelMaxX - travelMinX) * Math.max(0.0, Math.min(1.08, root.switchProgress))
    readonly property real thumbX: root.isRtl
        ? (root.trackWidth - logicalThumbX - thumbWidth)
        : logicalThumbX
    readonly property real thumbY: (root.trackHeight - thumbHeight) * 0.5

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

    function _toggle() {
        if (root.disabled) return
        root.checked = !root.checked
        root.toggled(root.checked)
        root.clicked(root.checked)
    }

    Item {
        id: trackHost
        width: root.trackWidth
        height: root.trackHeight
        anchors.verticalCenter: parent.verticalCenter
        x: root.hasTextBlock
            ? (root.isRtl ? (parent.width - width - DaixToken.dp(4)) : DaixToken.dp(4))
            : (parent.width - width) * 0.5

        // Фокус-ринг (только при клавиатурной навигации)
        Rectangle {
            visible: switchMouse.activeFocus && switchMouse.hasKeyboardFocus && !root.pressedDown && !root.disabled
            x: -DaixToken.dp(5)
            y: -DaixToken.dp(5)
            width: parent.width + DaixToken.dp(10)
            height: parent.height + DaixToken.dp(10)
            radius: DaixToken.radiusFull + DaixToken.dp(5)
            color: "transparent"
            border.width: DaixToken.dp(3)
            border.color: DaixTheme.secondary
        }

        // Трек переключателя
        Rectangle {
            id: trackRect
            anchors.fill: parent
            radius: DaixToken.radiusFull
            color: root.trackColor
            border.color: root.trackBorderColor
            border.width: root.trackBorderWidth

            Behavior on color {
                enabled: !root.reduceMotion
                ColorAnimation {
                    duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                    easing.type: DaixMotion.active.effectsFast.easingType
                }
            }
        }

        // State layer (40x40 dp halo вокруг ручки) без залипания
        Rectangle {
            x: root.thumbX + root.thumbWidth * 0.5 - width * 0.5
            y: root.thumbY + root.thumbHeight * 0.5 - height * 0.5
            width: DaixToken.dp(40)
            height: DaixToken.dp(40)
            radius: DaixToken.dp(20)
            color: root.checked ? DaixTheme.primary : DaixTheme.onSurface
            opacity: {
                if (root.disabled) return 0.0
                if (root.pressedDown) return DaixToken.pressedOpacity
                if (switchMouse.isHovered) return DaixToken.hoverOpacity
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

        // Ручка (thumb)
        Rectangle {
            id: thumbRect
            x: root.thumbX
            y: root.thumbY
            width: root.thumbWidth
            height: root.thumbHeight
            radius: Math.min(width, height) * 0.5
            color: root.thumbColor

            Behavior on color {
                enabled: !root.reduceMotion
                ColorAnimation {
                    duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                    easing.type: DaixMotion.active.effectsFast.easingType
                }
            }

            readonly property string activeIconGlyph: root.checked ? root.checkedIcon : root.uncheckedIcon

            DaixIcon {
                visible: root.showIcons && thumbRect.activeIconGlyph !== "" && Math.min(thumbRect.width, thumbRect.height) >= DaixToken.dp(18)
                anchors.centerIn: parent
                size: DaixToken.dp(16)
                source: root._isIconUrl(thumbRect.activeIconGlyph) ? thumbRect.activeIconGlyph : ""
                glyph: root._isIconUrl(thumbRect.activeIconGlyph) ? "" : thumbRect.activeIconGlyph
                color: root.thumbIconColor
                reduceMotion: root.reduceMotion
            }
        }
    }

    Column {
        id: textColumn
        visible: root.hasTextBlock
        anchors.verticalCenter: parent.verticalCenter
        x: root.isRtl ? DaixToken.dp(4) : (root.trackWidth + DaixToken.dp(16))
        width: Math.max(0, parent.width - root.trackWidth - DaixToken.dp(20))
        spacing: DaixToken.dp(2)

        Text {
            visible: root.label !== ""
            width: parent.width
            horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
            text: root.label
            color: DaixTheme.onSurface
            font.family: DaixType.bodyFamily
            font.pixelSize: DaixType.bodyLarge.pixelSize
            font.weight: root.checked
                         ? DaixType.bodyLarge.emphasizedWeight
                         : DaixType.bodyLarge.fontWeight
                         font.letterSpacing: root.checked
                         ? DaixType.bodyLarge.emphasizedLetterSpacing
                         : DaixType.bodyLarge.letterSpacing
                         elide: Text.ElideRight
                         }
                         Text {
                         visible: root.supportingText !== ""
                         width: parent.width
                         horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                         text: root.supportingText
                         color: DaixTheme.onSurfaceVariant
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
                         id: switchMouse
                         anchors.fill: parent
                         enabled: !root.disabled
                         hoverEnabled: true
                         property bool isHovered: false
                         property bool hasKeyboardFocus: false
                         onActiveFocusChanged: {
                         if (!activeFocus) hasKeyboardFocus = false
                         }
                         onEntered: isHovered = true
                         onExited: {
                         isHovered = false
                         root.pressedDown = false
                         }
                         onPressed: {
                         hasKeyboardFocus = false
                         root.pressedDown = true
                         }
                         onReleased: {
                         root.pressedDown = false
                         }
                         onCanceled: {
                         isHovered = false
                         root.pressedDown = false
                         }
                         onClicked: {
                         isHovered = false
                         root._toggle()
                         }
                         Keys.onReturnPressed: {
                         hasKeyboardFocus = true
                         if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                         root._toggle()
                         }
                         Keys.onSpacePressed: {
                         hasKeyboardFocus = true
                         if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                         root._toggle()
                         }
                         }
                         }//DaixSwitch
