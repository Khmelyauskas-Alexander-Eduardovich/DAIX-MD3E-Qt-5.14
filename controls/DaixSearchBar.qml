import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    property alias text: queryInput.text
    property string placeholder: "Search"
    property bool viewOpen: false
    property bool expandOnFocus: false
    property bool disabled: false
    property bool reduceMotion: DaixMotion.reduceMotion

    property string leadingIcon: "🔍"
    property string backIcon: "←"
    property string clearIcon: "✕"
    property string trailingIcon: ""
    property string avatarText: ""

    property var suggestions: []
    property string suggestionLabelRole: "label"
    property string suggestionIconRole: "icon"
    property string suggestionSubtitleRole: "subtitle"
    property int maxViewHeight: DaixToken.dp(280)

    signal queryChanged(string query)
    signal submitted(string query)
    signal suggestionClicked(int index, var itemData)
    signal trailingClicked()
    signal viewToggled(bool open)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int barHeight: DaixToken.dp(56)
    readonly property int minTouchTarget: DaixToken.dp(48)

    readonly property int suggestionCount: {
        if (!suggestions) return 0
        if (suggestions.count !== undefined) return suggestions.count
        if (suggestions.length !== undefined) return suggestions.length
        return 0
    }

    property real rawExpand: root.viewOpen ? 1.0 : 0.0
    property real fromExpand: rawExpand
    readonly property real springExpand: DaixMotion.springProgress(
        rawExpand,
        DaixMotion.active.spatialDefault
    )
    readonly property real expandFactor: root.reduceMotion
        ? (root.viewOpen ? 1.0 : 0.0)
        : (fromExpand + ((root.viewOpen ? 1.0 : 0.0) - fromExpand) * springExpand)

    onViewOpenChanged: {
        root.viewToggled(root.viewOpen)
        if (root.reduceMotion) {
            fromExpand = root.viewOpen ? 1.0 : 0.0
            rawExpand = root.viewOpen ? 1.0 : 0.0
            return
        }
        fromExpand = expandFactor
        expandAnim.stop()
        rawExpand = 0.0
        expandAnim.start()
    }

    NumberAnimation {
        id: expandAnim
        target: root
        property: "rawExpand"
        from: 0.0
        to: 1.0
        duration: DaixMotion.duration(DaixMotion.active.spatialDefault)
        easing.type: Easing.Linear
        onStopped: {
            root.fromExpand = root.viewOpen ? 1.0 : 0.0
        }
    }

    readonly property real clampedExpand: Math.max(0.0, Math.min(1.06, root.expandFactor))

    readonly property int viewBodyTargetHeight: {
        if (root.suggestionCount <= 0) return DaixToken.dp(72)
        var rawH = suggestionsColumn.implicitHeight + DaixToken.dp(16)
        return Math.max(DaixToken.dp(56), Math.min(root.maxViewHeight, rawH))
    }

    readonly property int currentViewBodyHeight: Math.max(0, Math.round(root.viewBodyTargetHeight * clampedExpand))

    readonly property real containerRadius: {
        var pillR = root.barHeight * 0.5
        var openR = DaixToken.radiusXl
        return pillR + (openR - pillR) * Math.max(0.0, Math.min(1.0, root.expandFactor))
    }

    implicitWidth: DaixToken.dp(320)
    implicitHeight: root.barHeight + (root.expandFactor > 0.005 ? (currentViewBodyHeight + DaixToken.dp(4)) : 0)
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

    readonly property color containerColor: root.viewOpen
        ? DaixTheme.surfaceContainerHighest
        : DaixTheme.surfaceContainerHigh

    function _suggestionAt(idx) {
        if (!suggestions || idx < 0 || idx >= suggestionCount) return null
        if (typeof suggestions.get === "function") return suggestions.get(idx)
        return suggestions[idx]
    }

    function _roleValue(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") {
            return role === root.suggestionLabelRole ? item : fallback
        }
        if (item[role] !== undefined) return item[role]
        if (role === "label") {
            if (item.title !== undefined) return item.title
            if (item.text !== undefined) return item.text
        }
        if (role === "icon" && item.leadingIcon !== undefined) return item.leadingIcon
        if (role === "subtitle" && item.supportingText !== undefined) return item.supportingText
        return fallback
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

    function clearQuery() {
        if (root.disabled) return
        queryInput.text = ""
        root.queryChanged("")
    }

    function openView() {
        if (root.disabled) return
        root.viewOpen = true
        queryInput.forceActiveFocus()
    }

    function closeView() {
        root.viewOpen = false
    }

    // Фон строки поиска и Search View на DaixRectangle
    Item {
        id: searchContainer
        width: parent.width
        height: root.barHeight + (root.expandFactor > 0.005 ? currentViewBodyHeight : 0)

        DaixRectangle {
            anchors.fill: parent
            fillColor: root.containerColor
            borderColor: root.viewOpen ? DaixTheme.outlineVariant : "transparent"
            borderWidth: root.viewOpen ? DaixToken.dp(1) : 0
            topLeftRadius: root.containerRadius
            topRightRadius: root.containerRadius
            bottomLeftRadius: root.containerRadius
            bottomRightRadius: root.containerRadius
        }

        // Верхняя строка поиска (56 dp)
        Item {
            id: topSearchRow
            width: parent.width
            height: root.barHeight

            Item {
                id: leadBtnHost
                anchors.verticalCenter: parent.verticalCenter
                x: root.isRtl ? (parent.width - width - DaixToken.dp(4)) : DaixToken.dp(4)
                width: root.minTouchTarget
                height: root.minTouchTarget

                readonly property string activeLeadGlyph: root.viewOpen ? root.backIcon : root.leadingIcon

                Rectangle {
                    anchors.centerIn: parent
                    width: DaixToken.dp(40)
                    height: DaixToken.dp(40)
                    radius: DaixToken.radiusFull
                    color: DaixTheme.onSurfaceVariant
                    opacity: {
                        if (root.disabled) return 0.0
                        if (leadMouse.pressed) return DaixToken.pressedOpacity
                        if (leadMouse.isHovered) return DaixToken.hoverOpacity
                        return 0.0
                    }
                }

                DaixIcon {
                    anchors.centerIn: parent
                    size: DaixToken.dp(24)
                    source: root._isIconUrl(leadBtnHost.activeLeadGlyph) ? leadBtnHost.activeLeadGlyph : ""
                    glyph: root._isIconUrl(leadBtnHost.activeLeadGlyph) ? "" : leadBtnHost.activeLeadGlyph
                    mirrorInRtl: root.viewOpen
                    color: DaixTheme.onSurfaceVariant
                    reduceMotion: root.reduceMotion
                }

                MouseArea {
                    id: leadMouse
                    anchors.fill: parent
                    enabled: !root.disabled
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                        isHovered = false
                        if (root.viewOpen) {
                            root.closeView()
                        } else {
                            queryInput.forceActiveFocus()
                            if (root.expandOnFocus) root.viewOpen = true
                        }
                    }
                }
            }

            Item {
                id: inputFieldHost
                anchors.verticalCenter: parent.verticalCenter
                x: root.isRtl
                    ? (rightActionsRow.width + DaixToken.dp(8))
                    : (leadBtnHost.x + leadBtnHost.width + DaixToken.dp(4))
                width: Math.max(
                    DaixToken.dp(60),
                    parent.width - leadBtnHost.width - rightActionsRow.width - DaixToken.dp(16)
                )
                height: DaixToken.dp(40)

                Text {
                    visible: queryInput.text.length === 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: root.placeholder
                    color: DaixTheme.onSurfaceVariant
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.bodyLarge.pixelSize
                    font.weight: DaixType.bodyLarge.fontWeight
                    font.letterSpacing: DaixType.bodyLarge.letterSpacing
                    elide: Text.ElideRight
                }

                TextInput {
                    id: queryInput
                    anchors.fill: parent
                    verticalAlignment: TextInput.AlignVCenter
                    horizontalAlignment: root.isRtl ? TextInput.AlignRight : TextInput.AlignLeft
                    enabled: !root.disabled
                    selectByMouse: true
                    clip: true
                    color: DaixTheme.onSurface
                    selectionColor: DaixTheme.primaryContainer
                    selectedTextColor: DaixTheme.onPrimaryContainer
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.bodyLarge.pixelSize
                    font.weight: DaixType.bodyLarge.fontWeight
                    font.letterSpacing: DaixType.bodyLarge.letterSpacing
                    onTextChanged: root.queryChanged(text)
                    onAccepted: root.submitted(text)
                    onActiveFocusChanged: {
                    if (activeFocus && root.expandOnFocus && !root.disabled) {
                    root.viewOpen = true
                    }
                    }
                    Keys.onEscapePressed: if (root.viewOpen) root.closeView()
                    }
                    }
                    Row {
                    id: rightActionsRow
                    anchors.verticalCenter: parent.verticalCenter
                    x: root.isRtl ? DaixToken.dp(4) : (parent.width - width - DaixToken.dp(4))
                    spacing: 0
                    layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                    Item {
                    id: clearBtnHost
                    visible: queryInput.text.length > 0 && !root.disabled
                    width: root.minTouchTarget
                    height: root.minTouchTarget
                    Rectangle {
                    anchors.centerIn: parent
                    width: DaixToken.dp(40)
                    height: DaixToken.dp(40)
                    radius: DaixToken.radiusFull
                    color: DaixTheme.onSurfaceVariant
                    opacity: {
                    if (clearMouse.pressed) return DaixToken.pressedOpacity
                    if (clearMouse.isHovered) return DaixToken.hoverOpacity
                    return 0.0
                    }
                    }
                    DaixIcon {
                    anchors.centerIn: parent
                    size: DaixToken.dp(20)
                    source: root._isIconUrl(root.clearIcon) ? root.clearIcon : ""
                    glyph: root._isIconUrl(root.clearIcon) ? "" : root.clearIcon
                    color: DaixTheme.onSurfaceVariant
                    reduceMotion: root.reduceMotion
                    }
                    MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                    isHovered = false
                    root.clearQuery()
                    queryInput.forceActiveFocus()
                    }
                    }
                    }
                    Item {
                    id: trailBtnHost
                    visible: root.trailingIcon !== "" || root.avatarText !== ""
                    width: root.minTouchTarget
                    height: root.minTouchTarget
                    Rectangle {
                    visible: root.avatarText !== "" && root.trailingIcon === ""
                    anchors.centerIn: parent
                    width: DaixToken.dp(32)
                    height: DaixToken.dp(32)
                    radius: width * 0.5
                    color: DaixTheme.primaryContainer
                    Text {
                    anchors.centerIn: parent
                    text: root.avatarText.length > 0 ? root.avatarText.charAt(0).toUpperCase() : ""
                    color: DaixTheme.onPrimaryContainer
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.labelLarge.pixelSize
                    font.weight: DaixType.labelLarge.emphasizedWeight
                    }
                    }
                    DaixIcon {
                    visible: root.trailingIcon !== ""
                    anchors.centerIn: parent
                    size: DaixToken.dp(24)
                    source: root._isIconUrl(root.trailingIcon) ? root.trailingIcon : ""
                    glyph: root._isIconUrl(root.trailingIcon) ? "" : root.trailingIcon
                    color: DaixTheme.onSurfaceVariant
                    reduceMotion: root.reduceMotion
                    }
                    MouseArea {
                    id: trailMouse
                    anchors.fill: parent
                    enabled: !root.disabled
                    hoverEnabled: true
                    onClicked: root.trailingClicked()
                    }
                    }
                    }
                    }
                    Rectangle {
                    id: viewDivider
                    visible: root.expandFactor > 0.01
                    anchors.top: topSearchRow.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: DaixToken.dp(1)
                    color: DaixTheme.outlineVariant
                    }
                    Flickable {
                    id: viewFlickable
                    visible: root.expandFactor > 0.005
                    anchors.top: viewDivider.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: Math.max(0, root.currentViewBodyHeight - DaixToken.dp(1))
                    contentWidth: width
                    contentHeight: suggestionsColumn.implicitHeight + DaixToken.dp(12)
                    clip: true
                    Column {
                    id: suggestionsColumn
                    width: parent.width
                    topPadding: DaixToken.dp(4)
                    spacing: DaixToken.dp(2)
                    Repeater {
                    id: suggRepeater
                    model: root.suggestionCount
                    delegate: Item {
                    id: suggRow
                    readonly property var sItem: root._suggestionAt(index)
                    readonly property string sLabel: String(root._roleValue(sItem, root.suggestionLabelRole, ""))
                    readonly property string sIcon: String(root._roleValue(sItem, root.suggestionIconRole, "🔍"))
                    readonly property string sSubtitle: String(root._roleValue(sItem, root.suggestionSubtitleRole, ""))
                    width: suggestionsColumn.width
                    height: sSubtitle !== "" ? DaixToken.dp(56) : DaixToken.dp(48)
                    // Скруглённая капсула подсветки подсказки (не вылезает за нижний радиус SearchView!)
                    Rectangle {
                    anchors.fill: parent
                    anchors.leftMargin: DaixToken.dp(8)
                    anchors.rightMargin: DaixToken.dp(8)
                    radius: DaixToken.radiusMd
                    color: DaixTheme.onSurface
                    opacity: {
                    if (suggMouse.pressed) return DaixToken.pressedOpacity
                    if (suggMouse.isHovered) return DaixToken.hoverOpacity
                    return 0.0
                    }
                    }
                    Row {
                    anchors.verticalCenter: parent.verticalCenter
                    x: DaixToken.dp(16)
                    width: Math.max(0, parent.width - DaixToken.dp(32))
                    spacing: DaixToken.dp(12)
                    layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                    DaixIcon {
                    visible: sIcon !== ""
                    anchors.verticalCenter: parent.verticalCenter
                    size: DaixToken.dp(20)
                    source: root._isIconUrl(sIcon) ? sIcon : ""
                    glyph: root._isIconUrl(sIcon) ? "" : sIcon
                    color: DaixTheme.onSurfaceVariant
                    reduceMotion: root.reduceMotion
                    }
                    Column {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.max(0, parent.width - (sIcon !== "" ? DaixToken.dp(32) : 0))
                    spacing: DaixToken.dp(1)
                    Text {
                    width: parent.width
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: sLabel
                    color: DaixTheme.onSurface
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.bodyLarge.pixelSize
                    font.weight: DaixType.bodyLarge.fontWeight
                    font.letterSpacing: DaixType.bodyLarge.letterSpacing
                    elide: Text.ElideRight
                    }
                    Text {
                    visible: sSubtitle !== ""
                    width: parent.width
                    horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                    text: sSubtitle
                    color: DaixTheme.onSurfaceVariant
                    font.family: DaixType.bodyFamily
                    font.pixelSize: DaixType.bodyMedium.pixelSize
                    font.weight: DaixType.bodyMedium.fontWeight
                    font.letterSpacing: DaixType.bodyMedium.letterSpacing
                    elide: Text.ElideRight
                    }
                    }
                    }
                    MouseArea {
                    id: suggMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    property bool isHovered: false
                    onEntered: isHovered = true
                    onExited: isHovered = false
                    onCanceled: isHovered = false
                    onClicked: {
                    isHovered = false
                    if (sLabel !== "") queryInput.text = sLabel
                    root.suggestionClicked(index, sItem)
                    }
                    }
                    }
                    }
                    }
                    }
                    }
                    }
