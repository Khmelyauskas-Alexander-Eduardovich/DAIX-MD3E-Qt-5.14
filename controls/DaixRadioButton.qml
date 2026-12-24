import QtQuick 2.12
import "../core"

Item {
    id: root

    // Состояние выбора и конфигурация радиокнопки M3 / M3E
    property bool checked: false
    property bool error: false
    property bool disabled: false
    property string label: ""
    property string supportingText: ""
    property bool reduceMotion: DaixMotion.reduceMotion

    signal toggled(bool checked)
    signal clicked(bool checked)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool hasTextBlock: root.label !== "" || root.supportingText !== ""

    // Геометрия по канонам M3 + M3E (20 dp кольцо, 2 dp обводка, 10 dp центр, 40 dp state layer)
    readonly property int outerDiameter: DaixToken.dp(20)
    readonly property int ringStroke: DaixToken.dp(2)
    readonly property int innerBaseDiameter: DaixToken.dp(10)
    readonly property int stateLayerSize: DaixToken.dp(40)
    readonly property int minTouchHeight: DaixToken.dp(48)

    // Пружинный прогресс активации внутреннего круга (0 = off, 1 = on)
    property real rawSelect: root.checked ? 1.0 : 0.0
    property real fromSelect: rawSelect
    readonly property real springSelect: DaixMotion.springProgress(
        rawSelect,
        DaixMotion.active.spatialFast
    )
    readonly property real selectFactor: root.reduceMotion
        ? (root.checked ? 1.0 : 0.0)
        : (fromSelect + ((root.checked ? 1.0 : 0.0) - fromSelect) * springSelect)

    onCheckedChanged: {
        if (root.reduceMotion) {
            fromSelect = root.checked ? 1.0 : 0.0
            rawSelect = root.checked ? 1.0 : 0.0
            return
        }
        fromSelect = selectFactor
        selectAnim.stop()
        rawSelect = 0.0
        selectAnim.start()
    }

    NumberAnimation {
        id: selectAnim
        target: root
        property: "rawSelect"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialFast)
        easing.type: Easing.Linear
        onStopped: {
            root.fromSelect = root.checked ? 1.0 : 0.0
        }
    }

    // Пружинный отклик при нажатии
    property bool pressedDown: false
    property real rawPress: 1.0
    readonly property real springPress: DaixMotion.springProgress(
        rawPress,
        DaixMotion.active.spatialFast
    )
    readonly property real pressScale: {
        if (root.reduceMotion || root.disabled) return 1.0
        if (root.pressedDown) return 0.90
        return 0.90 + 0.10 * springPress
    }

    onPressedDownChanged: {
        if (root.reduceMotion || root.disabled) {
            rawPress = 1.0
            return
        }
        if (!root.pressedDown) {
            pressAnim.stop()
            rawPress = 0.0
            pressAnim.start()
        }
    }

    NumberAnimation {
        id: pressAnim
        target: root
        property: "rawPress"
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

    // Цветовые токены M3 + M3E
    readonly property color activeColor: root.error ? DaixTheme.error : DaixTheme.primary
    readonly property color inactiveRingColor: {
        if (root.error) return DaixTheme.error
        if (radioMouse.isHovered && !root.disabled) return DaixTheme.onSurface
        return DaixTheme.onSurfaceVariant
    }
    readonly property color ringColor: root.checked ? activeColor : inactiveRingColor
    readonly property color stateLayerColor: {
        if (root.error) return DaixTheme.error
        return root.checked ? DaixTheme.primary : DaixTheme.onSurface
    }

    readonly property real clampedSelectFactor: Math.max(0.0, root.selectFactor)
    readonly property real innerDiameter: root.innerBaseDiameter * clampedSelectFactor

    function _activateRadio() {
        if (root.disabled) return
        if (!root.checked) {
            root.checked = true
            root.toggled(true)
        }
        root.clicked(root.checked)
    }

    // Touch-хост радиокнопки (минимум 48 dp)
    Item {
        id: touchHost
        width: root.minTouchHeight
        height: root.minTouchHeight
        anchors.verticalCenter: parent.verticalCenter
        x: root.hasTextBlock
            ? (root.isRtl ? (parent.width - width) : 0)
            : (parent.width - width) * 0.5

        // Фокус-ринг (только при навигации с клавиатуры)
        Rectangle {
            visible: radioMouse.hasKeyboardFocus && !root.pressedDown && !root.disabled
            x: (parent.width - root.stateLayerSize) * 0.5 - DaixToken.dp(5)
            y: (parent.height - root.stateLayerSize) * 0.5 - DaixToken.dp(5)
            width: root.stateLayerSize + DaixToken.dp(10)
            height: root.stateLayerSize + DaixToken.dp(10)
            radius: (root.stateLayerSize + DaixToken.dp(10)) * 0.5
            color: "transparent"
            border.width: DaixToken.dp(3)
            border.color: DaixTheme.secondary
        }

        // State layer (hover / pressed) без залипания после клика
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
                if (radioMouse.isHovered) return DaixToken.hoverOpacity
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

        // Внешнее кольцо 20 dp + внутренний активный круг 10 dp с пружинным отскоком
        Item {
            id: radioGlyphHost
            anchors.centerIn: parent
            width: root.outerDiameter
            height: root.outerDiameter
            transform: Scale {
                origin.x: radioGlyphHost.width * 0.5
                origin.y: radioGlyphHost.height * 0.5
                xScale: root.pressScale
                yScale: root.pressScale
            }

            Rectangle {
                id: outerRing
                anchors.fill: parent
                radius: width * 0.5
                color: "transparent"
                border.width: root.ringStroke
                border.color: root.ringColor

                Behavior on border.color {
                    enabled: !root.reduceMotion
                    ColorAnimation {
                        duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                        easing.type: DaixMotion.active.effectsFast.easingType
                    }
                }
            }

            Rectangle {
                id: innerDot
                visible: root.innerDiameter > 0.2
                anchors.centerIn: parent
                width: root.innerDiameter
                height: root.innerDiameter
                radius: width * 0.5
                color: root.activeColor
                opacity: Math.max(0.0, Math.min(1.0, root.clampedSelectFactor))
            }
        }
    }

    // Опциональная текстовая подпись и пояснение рядом с радиокнопкой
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
        id: radioMouse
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
        root._activateRadio()
        }
        Keys.onReturnPressed: {
        hasKeyboardFocus = true
        root._activateRadio()
        }
        Keys.onSpacePressed: {
        hasKeyboardFocus = true
        root._activateRadio()
        }
        }
        }
