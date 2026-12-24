import QtQuick 2.12
import "../core"
import "../controls"

Item {
    id: root

    // Официальный Material Stepper (Horizontal & Vertical, Linear & Non-Linear)
    property var model: []
    property int currentStep: 0
    property int orientation: Qt.Horizontal // Qt.Horizontal | Qt.Vertical
    property bool nonLinear: false
    property bool showVerticalActions: true
    property string continueText: qsTr("Continue")
    property string finishText: qsTr("Finish")
    property string backText: qsTr("Back")
    property bool reduceMotion: DaixMotion.reduceMotion

    // Ключи ролей
    property string labelRole: "label"
    property string subtitleRole: "subtitle"
    property string optionalRole: "optional"
    property string errorRole: "error"
    property string completedRole: "completed"
    property string disabledRole: "disabled"

    // Опциональный компонент контента для активного шага в вертикальном режиме
    property Component stepContent: null

    signal stepClicked(int index)
    signal currentStepChangedByUser(int index)
    signal finished()

    readonly property bool isVertical: root.orientation === Qt.Vertical
    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int count: !model ? 0 : (model.count !== undefined ? model.count : (model.length !== undefined ? model.length : 0))

    implicitWidth: DaixToken.dp(360)
    implicitHeight: root.isVertical ? Math.max(DaixToken.dp(180), verticalCol.implicitHeight) : DaixToken.dp(72)

    function _itemAt(idx) {
        if (!model || idx < 0 || idx >= count) return null
        return typeof model.get === "function" ? model.get(idx) : model[idx]
    }

    function _roleValue(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") {
            return role === root.labelRole ? item : fallback
        }
        if (item[role] !== undefined) return item[role]
        if (role === "label") return item.title !== undefined ? item.title : (item.text !== undefined ? item.text : fallback)
        if (role === "subtitle") return item.description !== undefined ? item.description : fallback
        return fallback
    }

    function isStepCompleted(idx) {
        var explicit = _roleValue(_itemAt(idx), root.completedRole, undefined)
        if (explicit !== undefined) return Boolean(explicit)
        return idx < root.currentStep
    }

    function isStepError(idx) {
        return Boolean(_roleValue(_itemAt(idx), root.errorRole, false))
    }

    function isStepDisabled(idx) {
        return Boolean(_roleValue(_itemAt(idx), root.disabledRole, false))
    }

    function canSelectStep(idx) {
        if (idx < 0 || idx >= root.count || isStepDisabled(idx)) return false
        if (root.nonLinear) return true
        return idx <= root.currentStep || isStepCompleted(idx)
    }

    function nextStep() {
        if (root.currentStep < root.count - 1) {
            root.currentStep += 1
            root.currentStepChangedByUser(root.currentStep)
        } else {
            root.finished()
        }
    }

    function previousStep() {
        if (root.currentStep > 0) {
            root.currentStep -= 1
            root.currentStepChangedByUser(root.currentStep)
        }
    }

    // =========================================================================
    // 1. ГОРИЗОНТАЛЬНЫЙ STEPPER
    // =========================================================================
    Row {
        id: horizontalRow
        visible: !root.isVertical
        anchors.fill: parent
        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight

        Repeater {
            model: root.count

            delegate: Item {
                id: hStep
                readonly property var rawItem: root._itemAt(index)
                readonly property string stepLabel: String(root._roleValue(rawItem, root.labelRole, ""))
                readonly property string stepSub: String(root._roleValue(rawItem, root.subtitleRole, ""))
                readonly property bool isOpt: Boolean(root._roleValue(rawItem, root.optionalRole, false))
                readonly property bool isErr: root.isStepError(index)
                readonly property bool isDone: root.isStepCompleted(index)
                readonly property bool isActive: root.currentStep === index
                readonly property bool isDis: root.isStepDisabled(index)
                readonly property bool clickable: root.canSelectStep(index)

                width: root.count > 0 ? (horizontalRow.width / root.count) : 0
                height: horizontalRow.height
                opacity: isDis ? DaixToken.disabledContentOpacity : 1.0

                // Левая соединительная линия
                Rectangle {
                    visible: index > 0
                    anchors.verticalCenter: hBadge.verticalCenter
                    x: root.isRtl ? (hBadge.x + hBadge.width + DaixToken.dp(8)) : 0
                    width: Math.max(0, (parent.width - hBadge.width) * 0.5 - DaixToken.dp(8))
                    height: DaixToken.dp(1)
                    color: (isDone || isActive) ? DaixTheme.primary : DaixTheme.outlineVariant
                }

                // Правая соединительная линия
                Rectangle {
                    visible: index < root.count - 1
                    anchors.verticalCenter: hBadge.verticalCenter
                    x: root.isRtl ? 0 : (hBadge.x + hBadge.width + DaixToken.dp(8))
                    width: Math.max(0, (parent.width - hBadge.width) * 0.5 - DaixToken.dp(8))
                    height: DaixToken.dp(1)
                    color: isDone ? DaixTheme.primary : DaixTheme.outlineVariant
                }

                // Круглый индикатор шага 24x24 dp
                Rectangle {
                    id: hBadge
                    anchors.top: parent.top
                    anchors.topMargin: DaixToken.dp(8)
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: DaixToken.dp(24)
                    height: DaixToken.dp(24)
                    radius: width * 0.5
                    color: {
                        if (isErr) return DaixTheme.error
                        if (isActive || isDone) return DaixTheme.primary
                        return DaixTheme.surfaceContainerHighest
                    }

                    DaixIcon {
                        visible: isDone && !isErr && !isActive
                        anchors.centerIn: parent
                        size: DaixToken.dp(14)
                        glyph: "✓"
                        color: DaixTheme.onPrimary
                        reduceMotion: root.reduceMotion
                    }

                    Text {
                        visible: isErr || isActive || !isDone
                        anchors.centerIn: parent
                        text: isErr ? "!" : String(index + 1)
                        color: isErr ? DaixTheme.onError : (isActive ? DaixTheme.onPrimary : DaixTheme.onSurfaceVariant)
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.labelSmall.pixelSize
                        font.weight: DaixType.labelSmall.emphasizedWeight
                    }
                }

                Column {
                    anchors.top: hBadge.bottom
                    anchors.topMargin: DaixToken.dp(6)
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.leftMargin: DaixToken.dp(4)
                    anchors.rightMargin: DaixToken.dp(4)
                    spacing: DaixToken.dp(1)

                    Text {
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: stepLabel
                        color: isErr ? DaixTheme.error : (isActive || isDone ? DaixTheme.onSurface : DaixTheme.onSurfaceVariant)
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.labelMedium.pixelSize
                        font.weight: isActive ? DaixType.labelMedium.emphasizedWeight : DaixType.labelMedium.fontWeight
                        elide: Text.ElideRight
                    }

                    Text {
                        visible: stepSub !== "" || isOpt
                        width: parent.width
                        horizontalAlignment: Text.AlignHCenter
                        text: stepSub !== "" ? stepSub : qsTr("Optional")
                        color: isErr ? DaixTheme.error : DaixTheme.onSurfaceVariant
                        font.family: DaixType.bodyFamily
                        font.pixelSize: DaixType.labelSmall.pixelSize
                        elide: Text.ElideRight
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    enabled: clickable
                    onClicked: {
                        root.stepClicked(index)
                        if (root.currentStep !== index) {
                            root.currentStep = index
                            root.currentStepChangedByUser(index)
                        }
                    }
                }
            }
        }
    }

    // =========================================================================
    // 2. ВЕРТИКАЛЬНЫЙ STEPPER (с раскрытием контента и кнопками действий)
    // =========================================================================
    Column {
        id: verticalCol
        visible: root.isVertical
        width: parent.width
        spacing: 0

        Repeater {
            model: root.count

            delegate: Item {
                id: vStep
                readonly property var rawItem: root._itemAt(index)
                readonly property string stepLabel: String(root._roleValue(rawItem, root.labelRole, ""))
                readonly property string stepSub: String(root._roleValue(rawItem, root.subtitleRole, ""))
                readonly property bool isOpt: Boolean(root._roleValue(rawItem, root.optionalRole, false))
                readonly property bool isErr: root.isStepError(index)
                readonly property bool isDone: root.isStepCompleted(index)
                readonly property bool isActive: root.currentStep === index
                readonly property bool isDis: root.isStepDisabled(index)
                readonly property bool clickable: root.canSelectStep(index)
                width: verticalCol.width
                height: vHeaderHost.height + (isActive ? vBodyHost.implicitHeight : DaixToken.dp(12))
                opacity: isDis ? DaixToken.disabledContentOpacity : 1.0
                // Вертикальная соединительная линия к следующему шагу
                Rectangle {
                visible: index < root.count - 1
                x: root.isRtl ? (parent.width - DaixToken.dp(24)) : DaixToken.dp(23)
                y: DaixToken.dp(40)
                width: DaixToken.dp(1)
                height: Math.max(0, parent.height - DaixToken.dp(44))
                color: isDone ? DaixTheme.primary : DaixTheme.outlineVariant
                }
                // Заголовок шага (48 dp touch target)
                Item {
                id: vHeaderHost
                width: parent.width
                height: DaixToken.dp(48)
                Rectangle {
                id: vBadge
                anchors.verticalCenter: parent.verticalCenter
                x: root.isRtl ? (parent.width - width - DaixToken.dp(12)) : DaixToken.dp(12)
                width: DaixToken.dp(24)
                height: DaixToken.dp(24)
                radius: width * 0.5
                color: {
                if (isErr) return DaixTheme.error
                if (isActive || isDone) return DaixTheme.primary
                return DaixTheme.surfaceContainerHighest
                }
                DaixIcon {
                visible: isDone && !isErr && !isActive
                anchors.centerIn: parent
                size: DaixToken.dp(14)
                glyph: "✓"
                color: DaixTheme.onPrimary
                reduceMotion: root.reduceMotion
                }
                Text {
                visible: isErr || isActive || !isDone
                anchors.centerIn: parent
                text: isErr ? "!" : String(index + 1)
                color: isErr ? DaixTheme.onError : (isActive ? DaixTheme.onPrimary : DaixTheme.onSurfaceVariant)
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.labelSmall.pixelSize
                font.weight: DaixType.labelSmall.emphasizedWeight
                }
                }
                Column {
                anchors.verticalCenter: parent.verticalCenter
                x: root.isRtl ? DaixToken.dp(12) : DaixToken.dp(48)
                width: Math.max(0, parent.width - DaixToken.dp(60))
                spacing: DaixToken.dp(1)
                Text {
                width: parent.width
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                text: stepLabel
                color: isErr ? DaixTheme.error : (isActive || isDone ? DaixTheme.onSurface : DaixTheme.onSurfaceVariant)
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.labelLarge.pixelSize
                font.weight: isActive ? DaixType.labelLarge.emphasizedWeight : DaixType.labelLarge.fontWeight
                elide: Text.ElideRight
                }
                Text {
                visible: stepSub !== "" || isOpt
                width: parent.width
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                text: stepSub !== "" ? stepSub : qsTr("Optional")
                color: isErr ? DaixTheme.error : DaixTheme.onSurfaceVariant
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodySmall.pixelSize
                elide: Text.ElideRight
                }
                }
                MouseArea {
                anchors.fill: parent
                enabled: clickable
                onClicked: {
                root.stepClicked(index)
                if (root.currentStep !== index) {
                root.currentStep = index
                root.currentStepChangedByUser(index)
                }
                }
                }
                }
                // Раскрывающийся контент активного шага + кнопки Continue / Back
                Column {
                id: vBodyHost
                visible: isActive
                y: vHeaderHost.height
                x: root.isRtl ? DaixToken.dp(12) : DaixToken.dp(48)
                width: Math.max(0, parent.width - DaixToken.dp(60))
                spacing: DaixToken.dp(12)
                Loader {
                width: parent.width
                active: isActive && root.stepContent !== null
                sourceComponent: root.stepContent
                onLoaded: {
                if (item && item.hasOwnProperty("stepIndex")) item.stepIndex = index
                if (item && item.hasOwnProperty("stepData")) item.stepData = rawItem
                }
                }
                Row {
                visible: root.showVerticalActions
                spacing: DaixToken.dp(8)
                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                DaixButton {
                variant: "filled"
                size: "small"
                text: index === root.count - 1 ? root.finishText : root.continueText
                reduceMotion: root.reduceMotion
                onClicked: root.nextStep()
                }
                DaixButton {
                visible: index > 0
                variant: "text"
                size: "small"
                text: root.backText
                reduceMotion: root.reduceMotion
                onClicked: root.previousStep()
                }
                }
                Item { width: 1; height: DaixToken.dp(8) }
                }
                }
                }
                }
                }
