import QtQuick 2.12
import "../core"

Item {
    id: root

    property string variant: "modal" // "modal" | "docked"
    property bool rangeMode: false
    property bool inputMode: false
    property int displayYear: 2026
    property int displayMonth: 12
    property int firstDayOfWeek: Qt.Monday

    property int selectedYear: 2026
    property int selectedMonth: 12
    property int selectedDay: 5

    property int startYear: -1
    property int startMonth: -1
    property int startDay: -1
    property int endYear: -1
    property int endMonth: -1
    property int endDay: -1

    property int todayYear: 2026
    property int todayMonth: 12
    property int todayDay: 5
    property string headerTitle: ""
    property string confirmText: "OK"
    property string dismissText: "Cancel"
    property string prevMonthGlyph: "‹"
    property string nextMonthGlyph: "›"
    property var monthNames: [
        "January", "February", "March", "April", "May", "June",
        "July", "August", "September", "October", "November", "December"
    ]
    property var weekdayLabels: ["S", "M", "T", "W", "T", "F", "S"]

    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    signal dateSelected(int year, int month, int day)
    signal rangeSelected(int sYear, int sMonth, int sDay, int eYear, int eMonth, int eDay)
    signal confirmed()
    signal dismissed()

    readonly property bool isModal: root.variant === "modal"
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft

    readonly property int daysInDisplayMonth: _daysInMonth(root.displayYear, root.displayMonth)
    readonly property int leadingEmptyCells: {
        var firstDow = new Date(root.displayYear, root.displayMonth - 1, 1).getDay()
        var startDow = (root.firstDayOfWeek === Qt.Sunday) ? 0 : 1
        return (firstDow - startDow + 7) % 7
    }

    readonly property var orderedWeekdays: {
        var res = []
        var startDow = (root.firstDayOfWeek === Qt.Sunday) ? 0 : 1
        for (var i = 0; i < 7; i++) {
            var idx = (startDow + i) % 7
            res.push(root.weekdayLabels && root.weekdayLabels.length > idx ? root.weekdayLabels[idx] : "")
        }
        return res
    }

    readonly property string monthTitleText: {
        var mIdx = Math.max(0, Math.min(11, root.displayMonth - 1))
        var mName = (root.monthNames && root.monthNames.length > mIdx) ? root.monthNames[mIdx] : String(root.displayMonth)
        return mName + " " + String(root.displayYear)
    }

    readonly property string selectionSummaryText: {
        if (root.rangeMode) {
            if (root.startYear > 0 && root.endYear > 0) {
                return _formatShortDate(root.startYear, root.startMonth, root.startDay)
                    + " – "
                    + _formatShortDate(root.endYear, root.endMonth, root.endDay)
            }
            if (root.startYear > 0) {
                return _formatShortDate(root.startYear, root.startMonth, root.startDay) + " – ..."
            }
            return root.headerTitle !== "" ? root.headerTitle : "Select range"
        }
        if (root.selectedYear > 0 && root.selectedMonth > 0 && root.selectedDay > 0) {
            return _formatShortDate(root.selectedYear, root.selectedMonth, root.selectedDay)
        }
        return root.headerTitle !== "" ? root.headerTitle : "Select date"
    }

    implicitWidth: DaixToken.dp(328)
    implicitHeight: root.inputMode ? DaixToken.dp(248) : (root.isModal ? DaixToken.dp(476) : DaixToken.dp(360))
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    function _isLeapYear(y) {
        return (y % 4 === 0 && y % 100 !== 0) || (y % 400 === 0)
    }

    function _daysInMonth(y, m) {
        if (m === 2) return _isLeapYear(y) ? 29 : 28
        if (m === 4 || m === 6 || m === 9 || m === 11) return 30
        return 31
    }

    function _pad2(n) {
        return n < 10 ? ("0" + String(n)) : String(n)
    }

    function _formatShortDate(y, m, d) {
        var mIdx = Math.max(0, Math.min(11, m - 1))
        var mName = (root.monthNames && root.monthNames.length > mIdx) ? String(root.monthNames[mIdx]) : _pad2(m)
        var shortM = mName.length > 3 ? mName.substring(0, 3) : mName
        return shortM + " " + String(d)
    }

    function _dateNum(y, m, d) {
        if (y <= 0 || m <= 0 || d <= 0) return -1
        return y * 10000 + m * 100 + d
    }

    function previousMonth() {
        if (root.disabled) return
        if (root.displayMonth <= 1) {
            root.displayMonth = 12
            root.displayYear -= 1
        } else {
            root.displayMonth -= 1
        }
    }

    function nextMonth() {
        if (root.disabled) return
        if (root.displayMonth >= 12) {
            root.displayMonth = 1
            root.displayYear += 1
        } else {
            root.displayMonth += 1
        }
    }

    function selectDay(day) {
        if (root.disabled || day < 1 || day > root.daysInDisplayMonth) return
        var y = root.displayYear
        var m = root.displayMonth

        if (!root.rangeMode) {
            root.selectedYear = y
            root.selectedMonth = m
            root.selectedDay = day
            root.dateSelected(y, m, day)
            return
        }

        var clickedVal = _dateNum(y, m, day)
        var startVal = _dateNum(root.startYear, root.startMonth, root.startDay)
        var endVal = _dateNum(root.endYear, root.endMonth, root.endDay)

        if (startVal < 0 || (startVal >= 0 && endVal >= 0)) {
            root.startYear = y
            root.startMonth = m
            root.startDay = day
            root.endYear = -1
            root.endMonth = -1
            root.endDay = -1
        } else {
            if (clickedVal < startVal) {
                root.endYear = root.startYear
                root.endMonth = root.startMonth
                root.endDay = root.startDay
                root.startYear = y
                root.startMonth = m
                root.startDay = day
            } else {
                root.endYear = y
                root.endMonth = m
                root.endDay = day
            }
            root.rangeSelected(root.startYear, root.startMonth, root.startDay, root.endYear, root.endMonth, root.endDay)
        }
        root.dateSelected(y, m, day)
    }

    function _isToday(day) {
        return root.displayYear === root.todayYear
            && root.displayMonth === root.todayMonth
            && day === root.todayDay
    }

    function _isSelectedSingle(day) {
        return !root.rangeMode
            && root.displayYear === root.selectedYear
            && root.displayMonth === root.selectedMonth
            && day === root.selectedDay
    }

    function _isRangeStart(day) {
        return root.rangeMode
            && root.displayYear === root.startYear
            && root.displayMonth === root.startMonth
            && day === root.startDay
    }

    function _isRangeEnd(day) {
        return root.rangeMode
            && root.displayYear === root.endYear
            && root.displayMonth === root.endMonth
            && day === root.endDay
    }

    function _isInRange(day) {
        if (!root.rangeMode) return false
        var sVal = _dateNum(root.startYear, root.startMonth, root.startDay)
        var eVal = _dateNum(root.endYear, root.endMonth, root.endDay)
        var cVal = _dateNum(root.displayYear, root.displayMonth, day)
        if (sVal < 0 || eVal < 0 || cVal < 0) return false
        var lo = Math.min(sVal, eVal)
        var hi = Math.max(sVal, eVal)
        return cVal > lo && cVal < hi
    }

    Rectangle {
        id: pickerSurface
        anchors.fill: parent
        radius: root.isModal ? DaixToken.radiusXl : DaixToken.radiusLg
        color: root.isModal ? DaixTheme.surfaceContainerHigh : DaixTheme.surfaceContainerLow
        border.width: root.isModal ? 0 : DaixToken.dp(1)
        border.color: DaixTheme.outlineVariant

        Column {
            anchors.fill: parent
            spacing: 0

            // Шапка модального Date Picker с кнопкой переключения календарь / ввод даты
            Item {
                visible: root.isModal
                width: parent.width
                height: DaixToken.dp(96)

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    x: root.isRtl ? DaixToken.dp(64) : DaixToken.dp(24)
                    width: Math.max(0, parent.width - DaixToken.dp(88))
                    spacing: DaixToken.dp(6)

                    Text {
                        width: parent.width
                        horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                        text: root.headerTitle !== "" ? root.headerTitle : (root.rangeMode ? "Select dates" : "Select date")
                        color: DaixTheme.onSurfaceVariant
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.labelMedium.pixelSize
                        font.weight: DaixType.labelMedium.fontWeight
                        elide: Text.ElideRight
                    }

                    Text {
                        width: parent.width
                        horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                        text: root.selectionSummaryText
                        color: DaixTheme.onSurface
                        font.family: DaixType.bodyFamily
font.pixelSize: DaixType.headlineLarge.pixelSize
font.weight: DaixType.headlineLarge.fontWeight
elide: Text.ElideRight
}
}
Item {
visible: !root.rangeMode
width: DaixToken.dp(48)
height: DaixToken.dp(48)
anchors.bottom: parent.bottom
anchors.bottomMargin: DaixToken.dp(8)
x: root.isRtl ? DaixToken.dp(12) : (parent.width - width - DaixToken.dp(12))
DaixIcon {
anchors.centerIn: parent
size: DaixToken.dp(22)
glyph: root.inputMode ? "📅" : "✎"
color: DaixTheme.onSurfaceVariant
reduceMotion: root.reduceMotion
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.inputMode = !root.inputMode
}
}
}
Rectangle {
visible: root.isModal
width: parent.width
height: DaixToken.dp(1)
color: DaixTheme.outlineVariant
}
// Поле ручного ввода даты (inputMode: true)
Item {
visible: root.inputMode
width: parent.width
height: DaixToken.dp(86)
DaixTextField {
anchors.centerIn: parent
width: parent.width - DaixToken.dp(48)
variant: "outlined"
label: "Date (DD/MM/YYYY)"
placeholderText: "DD/MM/YYYY"
text: root._pad2(root.selectedDay) + "/" + root._pad2(root.selectedMonth) + "/" + String(root.selectedYear)
onEditingFinished: {
var parts = text.split(/[/.-]/)
if (parts.length === 3) {
var d = parseInt(parts[0], 10)
var m = parseInt(parts[1], 10)
var y = parseInt(parts[2], 10)
if (!isNaN(d) && !isNaN(m) && !isNaN(y) && m >= 1 && m <= 12 && d >= 1 && d <= root._daysInMonth(y, m)) {
root.selectedYear = y
root.selectedMonth = m
root.selectedDay = d
root.displayYear = y
root.displayMonth = m
root.dateSelected(y, m, d)
}
}
}
}
}
// Навигация по месяцам
Row {
id: monthNavRow
visible: !root.inputMode
width: parent.width
height: DaixToken.dp(48)
leftPadding: DaixToken.dp(12)
rightPadding: DaixToken.dp(12)
layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
Item {
width: DaixToken.dp(48)
height: DaixToken.dp(48)
DaixIcon {
anchors.centerIn: parent
size: DaixToken.dp(20)
glyph: root.isRtl ? root.nextMonthGlyph : root.prevMonthGlyph
color: DaixTheme.onSurfaceVariant
reduceMotion: root.reduceMotion
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.previousMonth()
}
}
Item {
width: Math.max(0, parent.width - DaixToken.dp(120))
height: DaixToken.dp(48)
Text {
anchors.centerIn: parent
width: parent.width - DaixToken.dp(8)
horizontalAlignment: Text.AlignHCenter
text: root.monthTitleText
color: DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.titleSmall.pixelSize
font.weight: DaixType.titleSmall.emphasizedWeight
elide: Text.ElideRight
}
}
Item {
width: DaixToken.dp(48)
height: DaixToken.dp(48)
DaixIcon {
anchors.centerIn: parent
size: DaixToken.dp(20)
glyph: root.isRtl ? root.prevMonthGlyph : root.nextMonthGlyph
color: DaixTheme.onSurfaceVariant
reduceMotion: root.reduceMotion
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled
onClicked: root.nextMonth()
}
}
}
Row {
id: weekdayHeader
visible: !root.inputMode
width: parent.width
height: DaixToken.dp(32)
leftPadding: DaixToken.dp(12)
rightPadding: DaixToken.dp(12)
layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
readonly property real colW: Math.max(0, (parent.width - DaixToken.dp(24)) / 7)
Repeater {
model: 7
delegate: Item {
width: weekdayHeader.colW
height: DaixToken.dp(32)
Text {
anchors.centerIn: parent
text: root.orderedWeekdays[index]
color: DaixTheme.onSurfaceVariant
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.bodySmall.pixelSize
font.weight: DaixType.bodySmall.fontWeight
}
}
}
}
Grid {
id: daysGrid
visible: !root.inputMode
width: parent.width - DaixToken.dp(24)
x: DaixToken.dp(12)
height: Math.max(
DaixToken.dp(216),
parent.height
- (root.isModal ? (DaixToken.dp(97) + DaixToken.dp(64)) : DaixToken.dp(16))
- monthNavRow.height
- weekdayHeader.height
)
columns: 7
rows: 6
layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
readonly property real cellW: width / 7
readonly property real cellH: height / 6
readonly property real dayCircleSize: Math.min(DaixToken.dp(40), Math.min(cellW, cellH) - DaixToken.dp(4))
Repeater {
model: 42
delegate: Item {
id: dayCell
readonly property int dayNumber: {
var d = index - root.leadingEmptyCells + 1
return (d >= 1 && d <= root.daysInDisplayMonth) ? d : 0
}
readonly property bool isValidDay: dayNumber > 0
readonly property bool isToday: isValidDay && root._isToday(dayNumber)
readonly property bool isSingleSel: isValidDay && root._isSelectedSingle(dayNumber)
readonly property bool isStart: isValidDay && root._isRangeStart(dayNumber)
readonly property bool isEnd: isValidDay && root._isRangeEnd(dayNumber)
readonly property bool isEdge: isSingleSel || isStart || isEnd
readonly property bool inRange: isValidDay && root._isInRange(dayNumber)
width: daysGrid.cellW
height: daysGrid.cellH
Rectangle {
visible: dayCell.inRange || (dayCell.isStart && root.endYear > 0) || (dayCell.isEnd && root.startYear > 0)
x: {
if (dayCell.inRange) return 0
if (dayCell.isStart) return root.isRtl ? 0 : parent.width * 0.5
return root.isRtl ? parent.width * 0.5 : 0
}
y: (parent.height - daysGrid.dayCircleSize) * 0.5
width: dayCell.inRange ? parent.width : parent.width * 0.5
height: daysGrid.dayCircleSize
color: DaixTheme.secondaryContainer
opacity: 0.65
}
Rectangle {
visible: dayCell.isValidDay && (dayCell.isEdge || dayCell.isToday)
anchors.centerIn: parent
width: daysGrid.dayCircleSize
height: daysGrid.dayCircleSize
radius: width * 0.5
color: dayCell.isEdge ? DaixTheme.primary : "transparent"
border.width: (!dayCell.isEdge && dayCell.isToday) ? DaixToken.dp(1) : 0
border.color: DaixTheme.primary
}
Text {
visible: dayCell.isValidDay
anchors.centerIn: parent
text: dayCell.isValidDay ? String(dayCell.dayNumber) : ""
color: {
if (dayCell.isEdge) return DaixTheme.onPrimary
if (dayCell.inRange) return DaixTheme.onSecondaryContainer
if (dayCell.isToday) return DaixTheme.primary
return DaixTheme.onSurface
}
font.family: DaixType.bodyFamily
font.pixelSize: DaixType.bodyMedium.pixelSize
font.weight: dayCell.isEdge ? DaixType.labelLarge.emphasizedWeight : DaixType.bodyMedium.fontWeight
}
MouseArea {
anchors.fill: parent
enabled: !root.disabled && dayCell.isValidDay
onClicked: root.selectDay(dayCell.dayNumber)
}
}
}
}
Row {
visible: root.isModal
width: parent.width
height: DaixToken.dp(64)
leftPadding: DaixToken.dp(16)
rightPadding: DaixToken.dp(16)
spacing: DaixToken.dp(8)
layoutDirection: root.isRtl ? Qt.LeftToRight : Qt.RightToLeft
Item {
visible: root.confirmText !== ""
height: DaixToken.dp(48)
width: Math.max(DaixToken.dp(64), okText.implicitWidth + DaixToken.dp(24))
Text {
id: okText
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
visible: root.dismissText !== ""
height: DaixToken.dp(48)
width: Math.max(DaixToken.dp(64), cancelText.implicitWidth + DaixToken.dp(24))
Text {
id: cancelText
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
