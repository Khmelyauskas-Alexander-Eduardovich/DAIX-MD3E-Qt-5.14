import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    property string variant: "filled" // "filled" | "outlined"
    property string text: ""
    property alias textInput: inputField
    property string label: ""
    property string placeholderText: ""
    property string supportingText: ""
    property string errorText: ""
    property bool error: false
    property bool disabled: false
    property bool readOnly: false
    property bool multiline: false
    property int maximumLineCount: 4
    property int maxLength: 0
    property bool showCounter: false
    property int echoMode: TextInput.Normal
    property int inputMethodHints: Qt.ImhNone
    property alias validator: inputField.validator
    property bool reduceMotion: DaixMotion.reduceMotion

    property string leadingIcon: ""
    property string trailingIcon: ""
    property bool trailingIconInteractive: true
    property color backdropColor: DaixTheme.surface

    signal textEdited(string text)
    signal accepted()
    signal editingFinished()
    signal trailingIconClicked()
    signal leadingIconClicked()

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool isOutlined: root.variant === "outlined"
    readonly property bool isFocused: inputField.activeFocus && !root.disabled
    readonly property bool hasText: root.text.length > 0
    readonly property bool isLabelFloated: root.label !== "" && (root.isFocused || root.hasText || root.placeholderText !== "")

    readonly property string effectiveHelperText: root.error && root.errorText !== ""
        ? root.errorText
        : root.supportingText

    readonly property bool hasHelperRow: root.effectiveHelperText !== "" || (root.showCounter && root.maxLength > 0)

    readonly property int boxHeight: {
        if (!root.multiline) return Math.max(DaixToken.dp(48), DaixToken.dp(56))
        var lineH = DaixType.bodyLarge.pixelSize + DaixToken.dp(6)
        var lines = Math.max(1, Math.min(root.maximumLineCount, Math.max(1, inputField.lineCount)))
        var vPad = root.label !== "" ? DaixToken.dp(28) : DaixToken.dp(16)
        return Math.max(DaixToken.dp(56), lines * lineH + vPad)
    }

    implicitWidth: DaixToken.dp(240)
    implicitHeight: root.boxHeight + (root.hasHelperRow ? (DaixToken.dp(4) + helperRow.implicitHeight) : 0)
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    property real floatProgress: root.isLabelFloated ? 1.0 : 0.0
    Behavior on floatProgress {
        enabled: !root.reduceMotion
        SpringAnimation { spring: 5.0; damping: 0.44; epsilon: 0.01 }
    }

    readonly property bool accentActive: root.isFocused || root.error
    property real accentProgress: root.accentActive ? 1.0 : 0.0
    Behavior on accentProgress {
        enabled: !root.reduceMotion
        NumberAnimation {
            duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
            easing.type: DaixMotion.active.effectsFast.easingType
        }
    }

    onTextChanged: {
        if (inputField.text !== root.text) {
            inputField.text = root.text
        }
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

    function forceFocus() {
        if (!root.disabled) {
            inputField.forceActiveFocus()
        }
    }

    readonly property color containerFillColor: {
        if (root.isOutlined) return "transparent"
        return DaixTheme.darkMode ? DaixTheme.surfaceContainerHighest : DaixTheme.surfaceContainerHigh
    }

    readonly property color outlineColor: {
        if (root.error) return DaixTheme.error
        if (root.isFocused) return DaixTheme.primary
        if (fieldMouse.isHovered) return DaixTheme.onSurface
        return DaixTheme.outline
    }

    readonly property color labelColor: {
        if (root.error) return DaixTheme.error
        if (root.isFocused) return DaixTheme.primary
        return DaixTheme.onSurfaceVariant
    }

    readonly property color contentColor: DaixTheme.onSurface
    readonly property color helperColor: root.error ? DaixTheme.error : DaixTheme.onSurfaceVariant

    readonly property int leadingInset: root.leadingIcon !== "" ? DaixToken.dp(48) : DaixToken.dp(16)
    readonly property int trailingInset: root.trailingIcon !== "" ? DaixToken.dp(48) : DaixToken.dp(16)

    Item {
        id: fieldBox
        width: parent.width
        height: root.boxHeight

        // Аппаратный контейнер M3 (в filled скруглены только верхние углы 4 dp, в outlined все 4 угла!)
        DaixRectangle {
            id: bgRect
            anchors.fill: parent
            fillColor: root.containerFillColor
            borderColor: root.isOutlined ? root.outlineColor : "transparent"
            borderWidth: root.isOutlined
                ? (DaixToken.dp(1) + DaixToken.dp(1) * Math.max(0.0, Math.min(1.0, root.accentProgress)))
                : 0
            stateLayerColor: root.contentColor
            stateLayerOpacity: (!root.isOutlined && !root.disabled && fieldMouse.isHovered && !root.isFocused)
                ? DaixToken.hoverOpacity * 0.6
                : 0.0
            topLeftRadius: DaixToken.radiusXs
            topRightRadius: DaixToken.radiusXs
            bottomLeftRadius: root.isOutlined ? DaixToken.radiusXs : 0
            bottomRightRadius: root.isOutlined ? DaixToken.radiusXs : 0
        }

        // Нижняя линия индикатора для Filled варианта (1 dp -> 2 dp при фокусе/ошибке)
        Rectangle {
            id: activeIndicatorLine
            visible: !root.isOutlined
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            height: DaixToken.dp(1) + DaixToken.dp(1) * Math.max(0.0, Math.min(1.0, root.accentProgress))
            color: root.outlineColor
        }

        // Ведущая иконка
        Item {
            id: leadingSlot
            visible: root.leadingIcon !== ""
            width: DaixToken.dp(48)
            height: DaixToken.dp(48)
            anchors.verticalCenter: parent.verticalCenter
            x: root.isRtl ? (parent.width - width) : 0

            DaixIcon {
                anchors.centerIn: parent
                size: DaixToken.dp(24)
                source: root._isIconUrl(root.leadingIcon) ? root.leadingIcon : ""
                glyph: root._isIconUrl(root.leadingIcon) ? "" : root.leadingIcon
                color: root.error ? DaixTheme.error : DaixTheme.onSurfaceVariant
                reduceMotion: root.reduceMotion
            }

            MouseArea {
                anchors.fill: parent
                enabled: !root.disabled
                hoverEnabled: true
                onClicked: {
                    root.leadingIconClicked()
                    root.forceFocus()
                }
            }
        }

        // Ведомая иконка
        Item {
            id: trailingSlot
            visible: root.trailingIcon !== ""
            width: DaixToken.dp(48)
            height: DaixToken.dp(48)
            anchors.verticalCenter: parent.verticalCenter
            x: root.isRtl ? 0 : (parent.width - width)

            Rectangle {
                anchors.fill: parent
                anchors.margins: DaixToken.dp(4)
                radius: DaixToken.radiusFull
                color: root.error ? DaixTheme.error : DaixTheme.onSurfaceVariant
                opacity: {
                    if (root.disabled || !root.trailingIconInteractive) return 0.0
                    if (trailingMouse.pressed) return DaixToken.pressedOpacity
                    if (trailingMouse.isHovered) return DaixToken.hoverOpacity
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

            DaixIcon {
                anchors.centerIn: parent
                size: DaixToken.dp(24)
                source: root._isIconUrl(root.trailingIcon) ? root.trailingIcon : ""
                glyph: root._isIconUrl(root.trailingIcon) ? "" : root.trailingIcon
                color: root.error ? DaixTheme.error : DaixTheme.onSurfaceVariant
                reduceMotion: root.reduceMotion
            }

            MouseArea {
                id: trailingMouse
                anchors.fill: parent
                enabled: !root.disabled && root.trailingIconInteractive
                hoverEnabled: true
                property bool isHovered: false
                onEntered: isHovered = true
                onExited: isHovered = false
                onCanceled: isHovered = false
                onClicked: {
                    isHovered = false
                    root.trailingIconClicked()
                }
            }
        }

        Item {
            id: textArea
            x: root.isRtl ? root.trailingInset : root.leadingInset
            width: Math.max(0, parent.width - root.leadingInset - root.trailingInset)
            height: parent.height

            Text {
                visible: root.placeholderText !== "" && !root.hasText && (!root.label || root.floatProgress > 0.6)
                x: 0
                y: root.label !== "" ? DaixToken.dp(24) : (parent.height - implicitHeight) * 0.5
                width: parent.width
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                text: root.placeholderText
                color: DaixTheme.onSurfaceVariant
                opacity: 0.72
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodyLarge.pixelSize
                font.weight: DaixType.bodyLarge.fontWeight
                font.letterSpacing: DaixType.bodyLarge.letterSpacing
                elide: Text.ElideRight
                }
                TextInput {
                id: inputField
                x: 0
                y: {
                if (root.label !== "") {
                return root.isOutlined ? DaixToken.dp(18) : DaixToken.dp(24)
                }
                return root.multiline ? DaixToken.dp(14) : (parent.height - implicitHeight) * 0.5
                }
                width: parent.width
                height: root.multiline
                ? Math.max(DaixToken.dp(24), parent.height - y - DaixToken.dp(10))
                : implicitHeight
                text: root.text
                color: root.contentColor
                selectionColor: DaixTheme.primaryContainer
                selectedTextColor: DaixTheme.onPrimaryContainer
                enabled: !root.disabled
                readOnly: root.readOnly
                echoMode: root.echoMode
                inputMethodHints: root.inputMethodHints
                maximumLength: root.maxLength > 0 ? root.maxLength : 32767
                wrapMode: root.multiline ? TextInput.Wrap : TextInput.NoWrap
                clip: true
                selectByMouse: true
                horizontalAlignment: root.isRtl ? TextInput.AlignRight : TextInput.AlignLeft
                verticalAlignment: root.multiline ? TextInput.AlignTop : TextInput.AlignVCenter
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodyLarge.pixelSize
                font.weight: DaixType.bodyLarge.fontWeight
                font.letterSpacing: DaixType.bodyLarge.letterSpacing
                onTextChanged: {
                if (root.text !== text) {
                root.text = text
                root.textEdited(text)
                }
                }
                onAccepted: root.accepted()
                onEditingFinished: root.editingFinished()
                }
                }
                Rectangle {
                visible: root.isOutlined && root.label !== "" && root.floatProgress > 0.05
                x: floatingLabel.x - DaixToken.dp(4)
                y: floatingLabel.y
                width: Math.max(0, floatingLabel.width + DaixToken.dp(8))
                height: floatingLabel.height
                opacity: Math.max(0.0, Math.min(1.0, root.floatProgress))
                color: root.backdropColor
                }
                Text {
                id: floatingLabel
                visible: root.label !== ""
                readonly property real p: Math.max(0.0, Math.min(1.0, root.floatProgress))
                readonly property real restX: root.isRtl ? (parent.width - root.leadingInset - implicitWidth) : root.leadingInset
                readonly property real floatedX: {
                var targetX = root.isOutlined ? DaixToken.dp(12) : root.leadingInset
                if (root.isRtl) {
                return Math.max(DaixToken.dp(12), parent.width - targetX - implicitWidth)
                }
                return targetX
                }
                readonly property real restY: (parent.height - implicitHeight) * 0.5
                readonly property real floatedY: root.isOutlined
                ? -implicitHeight * 0.5
                : DaixToken.dp(8)
                x: restX + (floatedX - restX) * p
                y: restY + (floatedY - restY) * p
                width: Math.min(implicitWidth, Math.max(DaixToken.dp(40), parent.width - DaixToken.dp(24)))
                text: root.label
                color: root.labelColor
                font.family: DaixType.bodyFamily
                font.pixelSize: {
                var startSz = DaixType.bodyLarge.pixelSize
                var endSz = DaixType.bodySmall.pixelSize
                return startSz + (endSz - startSz) * p
                }
                font.weight: root.isFocused
                ? DaixType.bodySmall.emphasizedWeight
                : DaixType.bodySmall.fontWeight
                font.letterSpacing: root.isFocused
                ? DaixType.bodySmall.emphasizedLetterSpacing
                : DaixType.bodySmall.letterSpacing
                elide: Text.ElideRight
                }
                MouseArea {
                id: fieldMouse
                anchors.fill: parent
                enabled: !root.disabled
                hoverEnabled: true
                propagateComposedEvents: true
                property bool isHovered: false
                onEntered: isHovered = true
                onExited: isHovered = false
                onCanceled: isHovered = false
                onClicked: {
                root.forceFocus()
                mouse.accepted = false
                }
                }
                }
                Item {
                id: helperRow
                visible: root.hasHelperRow
                anchors.top: fieldBox.bottom
                anchors.topMargin: DaixToken.dp(4)
                width: parent.width
                height: Math.max(helperLabel.implicitHeight, counterLabel.implicitHeight)
                Text {
                id: helperLabel
                visible: root.effectiveHelperText !== ""
                x: root.isRtl ? (parent.width - width - DaixToken.dp(12)) : DaixToken.dp(12)
                width: Math.max(
                0,
                parent.width - DaixToken.dp(24) - (counterLabel.visible ? counterLabel.implicitWidth + DaixToken.dp(12) : 0)
                )
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                text: root.effectiveHelperText
                color: root.helperColor
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodySmall.pixelSize
                font.weight: root.error
                ? DaixType.bodySmall.emphasizedWeight
                : DaixType.bodySmall.fontWeight
                font.letterSpacing: DaixType.bodySmall.letterSpacing
                wrapMode: Text.WordWrap
                maximumLineCount: 2
                elide: Text.ElideRight
                }
                Text {
                id: counterLabel
                visible: root.showCounter && root.maxLength > 0
                x: root.isRtl ? DaixToken.dp(12) : (parent.width - width - DaixToken.dp(12))
                text: root.text.length + "/" + root.maxLength
                color: (root.maxLength > 0 && root.text.length > root.maxLength)
                ? DaixTheme.error
                : DaixTheme.onSurfaceVariant
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodySmall.pixelSize
                font.weight: DaixType.bodySmall.fontWeight
                font.letterSpacing: DaixType.bodySmall.letterSpacing
                }
                }
                }
