import QtQuick 2.12
import "../core"

Item {
    id: root

    property int hour: 9
    property int minute: 30
    property bool is24Hour: true
    property string period: "AM"
    property string activeSegment: "hours" // "hours" | "minutes"
    property bool inputMode: false

    property string headerTitle: "Select time"
    property string confirmText: "OK"
    property string dismissText: "Cancel"
    property string modeToggleGlyph: root.inputMode ? "◔" : "⌨"
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    signal timeSelected(int hour, int minute, string period)
    signal confirmed()
    signal dismissed()

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool isInner24Hour: root.is24Hour && root.activeSegment === "hours" && (root.hour === 0 || root.hour >= 13)

    readonly property string formattedHour: {
        if (root.is24Hour) {
            var h24 = ((root.hour % 24) + 24) % 24
            return h24 < 10 ? ("0" + String(h24)) : String(h24)
        }
        var h12 = root.hour % 12
        if (h12 === 0) h12 = 12
        return String(h12)
    }

    readonly property string formattedMinute: {
        var m = ((root.minute % 60) + 60) % 60
        return m < 10 ? ("0" + String(m)) : String(m)
    }

    readonly property real handAngleDeg: {
        if (root.activeSegment === "minutes") {
            return (root.minute % 60) * 6.0
        }
        return (root.hour % 12) * 30.0
    }

    readonly property var dialNumbers: {
        if (root.activeSegment === "minutes") {
            return [5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55, 0]
        }
        return [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12]
    }

    readonly property var innerDialNumbers: [13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 0]

    implicitWidth: DaixToken.dp(328)
    implicitHeight: root.inputMode ? DaixToken.dp(236) : DaixToken.dp(468)
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    function setHourValue(h) {
        if (root.disabled) return
        if (root.is24Hour) {
            root.hour = ((h % 24) + 24) % 24
        } else {
            var v = ((h - 1) % 12 + 12) % 12 + 1
            root.hour = v
        }
        root.timeSelected(root.hour, root.minute, root.period)
    }

    function setMinuteValue(m) {
        if (root.disabled) return
        root.minute = ((m % 60) + 60) % 60
        root.timeSelected(root.hour, root.minute, root.period)
    }

    function setAmPm(p) {
        if (root.disabled || root.is24Hour) return
        root.period = (p === "PM") ? "PM" : "AM"
        root.timeSelected(root.hour, root.minute, root.period)
    }

    function _updateFromPointer(px, py, dialSize) {
        var cx = dialSize * 0.5
        var cy = dialSize * 0.5
        var dx = px - cx
        var dy = py - cy
        var dist = Math.sqrt(dx * dx + dy * dy)
        if (dist < DaixToken.dp(8)) return

        var rad = Math.atan2(dx, -dy)
        var deg = rad * 180.0 / Math.PI
        if (deg < 0) deg += 360.0

        if (root.activeSegment === "minutes") {
            var minVal = Math.round(deg / 6.0) % 60
            root.setMinuteValue(minVal)
        } else {
            var step12 = Math.round(deg / 30.0) % 12
            var hour12 = step12 === 0 ? 12 : step12
            if (root.is24Hour) {
                var outerRadius = dialSize * 0.40
                var innerRadius = dialSize * 0.25
                var isInner = dist < (outerRadius + innerRadius) * 0.5
                if (isInner) {
                    root.setHourValue(hour12 === 12 ? 0 : (hour12 + 12))
                } else {
                    root.setHourValue(hour12)
                }
            } else {
                root.setHourValue(hour12)
            }
        }
    }

    Rectangle {
        id: timeSurface
        anchors.fill: parent
        radius: DaixToken.radiusXl
        color: DaixTheme.surfaceContainerHigh

        Column {
            anchors.fill: parent
            anchors.margins: DaixToken.dp(20)
            spacing: DaixToken.dp(16)

            Text {
                width: parent.width
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                text: root.headerTitle
                color: DaixTheme.onSurfaceVariant
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.labelMedium.pixelSize
                font.weight: DaixType.labelMedium.fontWeight
                font.letterSpacing: DaixType.labelMedium.letterSpacing
                elide: Text.ElideRight
            }

            Row {
                id: timeDisplayRow
                width: parent.width
                height: DaixToken.dp(72)
                spacing: DaixToken.dp(8)
                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

                readonly property int ampmWidth: root.is24Hour ? 0 : DaixToken.dp(56)
                readonly property int colonWidth: DaixToken.dp(20)
                readonly property int boxWidth: Math.max(
                    DaixToken.dp(68),
                    Math.floor((width - ampmWidth - colonWidth - (root.is24Hour ? DaixToken.dp(8) : DaixToken.dp(16))) * 0.5)
                )

                // Карточка часов (поддерживает и клик на циферблате, и прямой ввод цифр в inputMode!)
                Item {
                    id: hourBox
                    width: timeDisplayRow.boxWidth
                    height: DaixToken.dp(72)

                    readonly property bool isActive: root.activeSegment === "hours"

                    Rectangle {
                        anchors.fill: parent
                        radius: DaixToken.radiusSm
                        color: hourBox.isActive ? DaixTheme.primaryContainer : DaixTheme.surfaceContainerHighest
                        border.width: hourBox.isActive ? DaixToken.dp(2) : 0
                        border.color: hourBox.isActive ? DaixTheme.primary : "transparent"
                    }

                    Text {
                        visible: !root.inputMode
                        anchors.centerIn: parent
                        text: root.formattedHour
                        color: hourBox.isActive ? DaixTheme.onPrimaryContainer : DaixTheme.onSurface
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.displayMedium.pixelSize
                        font.weight: DaixType.displayMedium.fontWeight
                    }

                    TextInput {
                        visible: root.inputMode
                        anchors.fill: parent
                        horizontalAlignment: TextInput.AlignHCenter
                        verticalAlignment: TextInput.AlignVCenter
                        maximumLength: 2
                        inputMethodHints: Qt.ImhDigitsOnly
                        text: root.formattedHour
                        color: hourBox.isActive ? DaixTheme.onPrimaryContainer : DaixTheme.onSurface
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.displayMedium.pixelSize
                        font.weight: DaixType.displayMedium.fontWeight
                        onActiveFocusChanged: if (activeFocus) root.activeSegment = "hours"
                        onEditingFinished: {
                            var v = parseInt(text, 10)
                            if (!isNaN(v)) root.setHourValue(v)
                            text = root.formattedHour
                        }
                    }

                    MouseArea {
                        visible: !root.inputMode
                        anchors.fill: parent
                        enabled: !root.disabled
                        onClicked: root.activeSegment = "hours"
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    width: timeDisplayRow.colonWidth
                    horizontalAlignment: Text.AlignHCenter
                    text: ":"
                    color: DaixTheme.onSurface
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.displayMedium.pixelSize
                    font.weight: DaixType.displayMedium.fontWeight
                }

                // Карточка минут (поддерживает и клик на циферблате, и прямой ввод цифр в inputMode!)
                Item {
                    id: minuteBox
                    width: timeDisplayRow.boxWidth
                    height: DaixToken.dp(72)

                    readonly property bool isActive: root.activeSegment === "minutes"

                    Rectangle {
                        anchors.fill: parent
                        radius: DaixToken.radiusSm
                        color: minuteBox.isActive ? DaixTheme.primaryContainer : DaixTheme.surfaceContainerHighest
                        border.width: minuteBox.isActive ? DaixToken.dp(2) : 0
                        border.color: minuteBox.isActive ? DaixTheme.primary : "transparent"
                    }

                    Text {
                        visible: !root.inputMode
                        anchors.centerIn: parent
                        text: root.formattedMinute
                        color: minuteBox.isActive ? DaixTheme.onPrimaryContainer : DaixTheme.onSurface
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.displayMedium.pixelSize
                        font.weight: DaixType.displayMedium.fontWeight
                    }

                    TextInput {
visible: root.inputMode
anchors.fill: parent
horizontalAlignment: TextInput.AlignHCenter
verticalAlignment: TextInput.AlignVCenter
maximumLength: 2
inputMethodHints: Qt.ImhDigitsOnly
text: root.formattedMinute
color: minuteBox.isActive ? DaixTheme.onPrimaryContainer : DaixTheme.onSurface
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.displayMedium.pixelSize
font.weight: DaixType.displayMedium.fontWeight
onActiveFocusChanged: if (activeFocus) root.activeSegment = "minutes"
onEditingFinished: {
var v = parseInt(text, 10)
if (!isNaN(v)) root.setMinuteValue(v)
text = root.formattedMinute
}
}
MouseArea {
visible: !root.inputMode
anchors.fill: parent
enabled: !root.disabled
onClicked: root.activeSegment = "minutes"
}
}
// Переключатель AM / PM
Column {
visible: !root.is24Hour
width: DaixToken.dp(56)
height: DaixToken.dp(72)
spacing: DaixToken.dp(2)
Rectangle {
width: parent.width
height: DaixToken.dp(35)
radius: DaixToken.radiusXs
color: root.period === "AM" ? DaixTheme.tertiaryContainer : "transparent"
border.width: DaixToken.dp(1)
border.color: DaixTheme.outline
Text {
anchors.centerIn: parent
text: "AM"
color: root.period === "AM" ? DaixTheme.onTertiaryContainer : DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.titleSmall.pixelSize
font.weight: DaixType.titleSmall.emphasizedWeight
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.setAmPm("AM")
}
}
Rectangle {
width: parent.width
height: DaixToken.dp(35)
radius: DaixToken.radiusXs
color: root.period === "PM" ? DaixTheme.tertiaryContainer : "transparent"
border.width: DaixToken.dp(1)
border.color: DaixTheme.outline
Text {
anchors.centerIn: parent
text: "PM"
color: root.period === "PM" ? DaixTheme.onTertiaryContainer : DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.titleSmall.pixelSize
font.weight: DaixType.titleSmall.emphasizedWeight
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.setAmPm("PM")
}
}
}
}
// Циферблат M3 с внешним и внутренним (24ч) кольцами
Item {
id: dialContainer
visible: !root.inputMode
width: parent.width
height: DaixToken.dp(248)
readonly property int dialSize: Math.min(parent.width, DaixToken.dp(248))
readonly property real radiusOuter: dialSize * 0.39
readonly property real radiusInner: dialSize * 0.25
readonly property real activeHandRadius: root.isInner24Hour ? radiusInner : radiusOuter
Rectangle {
id: dialFace
anchors.centerIn: parent
width: dialContainer.dialSize
height: dialContainer.dialSize
radius: width * 0.5
color: DaixTheme.surfaceContainerHighest
// Стрелка циферблата
Rectangle {
id: dialHand
x: parent.width * 0.5 - width * 0.5
y: parent.height * 0.5 - height
width: DaixToken.dp(2)
height: dialContainer.activeHandRadius
color: DaixTheme.primary
transform: Rotation {
origin.x: dialHand.width * 0.5
origin.y: dialHand.height
angle: root.handAngleDeg
}
}
// Центральная точка
Rectangle {
anchors.centerIn: parent
width: DaixToken.dp(8)
height: DaixToken.dp(8)
radius: width * 0.5
color: DaixTheme.primary
}
// Залитый кружок выделения на конце стрелки (M3 primary)
Rectangle {
id: handKnob
readonly property real rad: (root.handAngleDeg - 90.0) * Math.PI / 180.0
x: parent.width * 0.5 + Math.cos(rad) * dialContainer.activeHandRadius - width * 0.5
y: parent.height * 0.5 + Math.sin(rad) * dialContainer.activeHandRadius - height * 0.5
width: DaixToken.dp(40)
height: DaixToken.dp(40)
radius: width * 0.5
color: DaixTheme.primary
}
// Внешнее кольцо чисел (1..12 или 00..55)
Repeater {
model: 12
delegate: Item {
readonly property int numVal: root.dialNumbers[index]
readonly property real angRad: ((index + 1) * 30.0 - 90.0) * Math.PI / 180.0
readonly property int cellSz: DaixToken.dp(36)
readonly property bool isChosen: {
if (root.activeSegment === "minutes") return root.minute === numVal
if (root.is24Hour) return root.hour === numVal
var h12 = root.hour % 12
if (h12 === 0) h12 = 12
return h12 === numVal
}
x: dialFace.width * 0.5 + Math.cos(angRad) * dialContainer.radiusOuter - width * 0.5
y: dialFace.height * 0.5 + Math.sin(angRad) * dialContainer.radiusOuter - height * 0.5
width: cellSz
height: cellSz
Text {
anchors.centerIn: parent
text: root.activeSegment === "minutes" && numVal < 10 ? ("0" + String(numVal)) : String(numVal)
color: isChosen ? DaixTheme.onPrimary : DaixTheme.onSurface
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.bodyLarge.pixelSize
font.weight: isChosen ? DaixType.labelLarge.emphasizedWeight : DaixType.bodyLarge.fontWeight
}
}
}
// Внутреннее кольцо чисел для 24-часового формата (13..23, 00)
Repeater {
model: (root.is24Hour && root.activeSegment === "hours") ? 12 : 0
delegate: Item {
readonly property int numVal: root.innerDialNumbers[index]
readonly property real angRad: ((index + 1) * 30.0 - 90.0) * Math.PI / 180.0
readonly property int cellSz: DaixToken.dp(32)
readonly property bool isChosen: root.hour === numVal
x: dialFace.width * 0.5 + Math.cos(angRad) * dialContainer.radiusInner - width * 0.5
y: dialFace.height * 0.5 + Math.sin(angRad) * dialContainer.radiusInner - height * 0.5
width: cellSz
height: cellSz
Text {
anchors.centerIn: parent
text: numVal === 0 ? "00" : String(numVal)
color: isChosen ? DaixTheme.onPrimary : DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.bodyMedium.pixelSize
font.weight: isChosen ? DaixType.labelLarge.emphasizedWeight : DaixType.bodyMedium.fontWeight
}
}
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onPressed: root._updateFromPointer(mouse.x, mouse.y, dialFace.width)
onPositionChanged: {
if (pressed) root._updateFromPointer(mouse.x, mouse.y, dialFace.width)
}
onReleased: {
// По гайду M3: после выбора часа автоматически переключаем на минуты
if (root.activeSegment === "hours") {
root.activeSegment = "minutes"
}
}
}
}
}
// Нижняя строка действий
Row {
width: parent.width
height: DaixToken.dp(48)
layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
Item {
width: DaixToken.dp(48)
height: DaixToken.dp(48)
DaixIcon {
anchors.centerIn: parent
size: DaixToken.dp(22)
glyph: root.modeToggleGlyph
color: DaixTheme.onSurface
reduceMotion: root.reduceMotion
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.inputMode = !root.inputMode
}
}
Item {
width: Math.max(0, parent.width - DaixToken.dp(48) - okAction.width - cancelAction.width - DaixToken.dp(8))
height: DaixToken.dp(48)
}
Row {
spacing: DaixToken.dp(8)
layoutDirection: root.isRtl ? Qt.LeftToRight : Qt.RightToLeft
Item {
id: okAction
visible: root.confirmText !== ""
height: DaixToken.dp(48)
width: Math.max(DaixToken.dp(56), okLabel.implicitWidth + DaixToken.dp(16))
Text {
id: okLabel
anchors.centerIn: parent
text: root.confirmText
color: DaixTheme.primary
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.labelLarge.pixelSize
font.weight: DaixType.labelLarge.emphasizedWeight
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.confirmed()
}
}
Item {
id: cancelAction
visible: root.dismissText !== ""
height: DaixToken.dp(48)
width: Math.max(DaixToken.dp(56), cancelLabel.implicitWidth + DaixToken.dp(16))
Text {
id: cancelLabel
anchors.centerIn: parent
text: root.dismissText
color: DaixTheme.primary
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.labelLarge.pixelSize
font.weight: DaixType.labelLarge.emphasizedWeight
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.dismissed()
}
}
}
}
}
}
}
