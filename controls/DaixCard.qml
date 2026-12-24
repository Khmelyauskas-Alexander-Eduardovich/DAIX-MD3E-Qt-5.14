//DaixCard
import QtQuick 2.12
import "../core"

Item {
    id: root

    // Вариант ("elevated" | "filled" | "outlined") и поведение M3E
    property string variant: "elevated"
    property bool interactive: false
    property bool selectable: false
    property bool checked: false
    property bool disabled: false
    property bool expressiveRadius: false
    property bool reduceMotion: DaixMotion.reduceMotion

    // Типовые слоты контента карточки
    property string headline: ""
    property string subhead: ""
    property string supportingText: ""
    property string meta: ""
    property string icon: ""
    property string avatar: ""
    property url mediaSource: ""
    property int mediaHeight: DaixToken.dp(160)
    property int padding: DaixToken.dp(16)

    // Свободный внутренний контент
    default property alias content: customContentContainer.data

    signal clicked()
    signal pressed()
    signal toggled(bool checked)

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool isActionable: root.interactive || root.selectable
    readonly property bool hasMedia: root.mediaSource.toString() !== ""
    readonly property bool hasLeading: root.avatar !== "" || root.icon !== ""
    readonly property bool hasHeaderMeta: root.meta !== ""
    readonly property bool hasTextBlock: root.headline !== "" || root.subhead !== "" || root.supportingText !== ""
    readonly property bool hasCustomContent: customContentContainer.children.length > 0

    // M3E shape tokens: 12 dp по умолчанию, 28 dp при expressiveRadius
    readonly property real baseRadius: root.expressiveRadius ? DaixToken.radiusXl : DaixToken.radiusMd

    property bool isCardPressed: false
    property real pressScale: (root.isActionable && root.isCardPressed && !root.disabled) ? 0.985 : 1.0
    Behavior on pressScale {
        enabled: !root.reduceMotion
        SpringAnimation {
            spring: 4.5
            damping: 0.34
            epsilon: 0.005
        }
    }

    // Роли контейнеров M3E
    readonly property color containerColor: {
        if (root.checked) return DaixTheme.secondaryContainer
        if (root.variant === "filled") {
            return DaixTheme.surfaceContainerHighest
        }
        if (root.variant === "outlined") {
            return DaixTheme.surface
        }
        return DaixTheme.surfaceContainerLow
    }

    readonly property color fgColor: root.checked
        ? DaixTheme.onSecondaryContainer
        : DaixTheme.onSurface

    readonly property color subFgColor: root.checked
        ? DaixTheme.onSecondaryContainer
        : DaixTheme.onSurfaceVariant

    readonly property color borderColor: {
        if (root.variant === "outlined") {
            return root.checked ? DaixTheme.primary : DaixTheme.outlineVariant
        }
        if (root.variant === "elevated") {
            return Qt.rgba(DaixTheme.outlineVariant.r, DaixTheme.outlineVariant.g, DaixTheme.outlineVariant.b, 0.22)
        }
        return "transparent"
    }

    readonly property int borderWidthPx: (root.variant === "outlined" || root.variant === "elevated") ? DaixToken.dp(1) : 0

    readonly property int customTopSpacing: {
        if (!root.hasCustomContent) return 0
        if (root.hasTextBlock || root.hasLeading || root.hasHeaderMeta) return root.padding
        if (root.hasMedia) return root.padding
        return root.padding
    }

    readonly property int computedHeight: {
        var h = 0
        if (root.hasMedia) h += root.mediaHeight
        if (root.hasTextBlock || root.hasLeading || root.hasHeaderMeta) {
            h += root.padding + bodyColumn.implicitHeight + (root.hasCustomContent ? 0 : root.padding)
        }
        if (root.hasCustomContent) {
            h += root.customTopSpacing + customContentContainer.implicitHeight + root.padding
        }
        if (h <= 0) h = DaixToken.dp(88)
        return root.isActionable ? Math.max(DaixToken.dp(48), h) : h
    }

    implicitWidth: DaixToken.dp(320)
    implicitHeight: computedHeight
    opacity: root.disabled ? DaixToken.disabledContentOpacity : 1.0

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

    function _activateCard() {
        if (root.disabled || !root.isActionable) return
        if (root.selectable) {
            root.checked = !root.checked
            root.toggled(root.checked)
        }
        root.clicked()
    }

    // Мягкая 3-слойная elevation-тень M3E для elevated-карточки (60 FPS без шейдеров)
    Repeater {
        model: (root.variant === "elevated" && !root.disabled) ? 3 : 0
        Rectangle {
            readonly property real spread: DaixToken.dp((index + 1) * 1.2)
            readonly property real yOffset: DaixToken.dp(index + 1)
            x: -spread * 0.5
            y: yOffset
            width: root.width + spread
            height: root.height + spread * 0.35
            radius: root.baseRadius + spread * 0.5
            color: DaixTheme.shadow
            opacity: {
                var base = root.isCardPressed ? 0.04 : 0.07
                return (DaixTheme.darkMode ? base * 1.5 : base) / (index + 1)
            }
            transform: Scale {
                origin.x: width * 0.5
                origin.y: height * 0.5
                xScale: root.pressScale
                yScale: root.pressScale
            }
        }
    }

    // Фокус-ринг M3E (только при навигации с клавиатуры)
    Rectangle {
        visible: root.isActionable && cardMouse.activeFocus && cardMouse.hasKeyboardFocus && !root.isCardPressed && !root.disabled
        x: -DaixToken.dp(5)
        y: -DaixToken.dp(5)
        width: parent.width + DaixToken.dp(10)
        height: parent.height + DaixToken.dp(10)
        radius: root.baseRadius + DaixToken.dp(5)
        color: "transparent"
        border.width: DaixToken.dp(3)
        border.color: DaixTheme.secondary
        z: 3
    }

    // Основная поверхность карточки
    Rectangle {
        id: cardSurface
        anchors.fill: parent
        radius: root.baseRadius
        color: root.containerColor
        border.color: root.borderColor
        border.width: root.borderWidthPx
        transform: Scale {
            origin.x: cardSurface.width * 0.5
            origin.y: cardSurface.height * 0.5
            xScale: root.pressScale
            yScale: root.pressScale
        }

        Behavior on color {
            enabled: !root.reduceMotion
            ColorAnimation {
                duration: DaixMotion.effectsDuration(DaixMotion.active.effectsFast)
                easing.type: DaixMotion.active.effectsFast.easingType
            }
        }

        // M3E state layer (hover / pressed) с точным скруглением карточки
        Rectangle {
            anchors.fill: parent
            radius: cardSurface.radius
            color: root.fgColor
            opacity: {
                if (root.disabled || !root.isActionable) return 0.0
                if (root.isCardPressed) return DaixToken.pressedOpacity
                if (cardMouse.isHovered) return DaixToken.hoverOpacity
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

        // MouseArea карточки под контентом (чтобы кнопки внутри карточки кликались свободно!)
        MouseArea {
            id: cardMouse
            anchors.fill: parent
            enabled: root.isActionable && !root.disabled
            hoverEnabled: true
            property bool isHovered: false
            property bool hasKeyboardFocus: false

            onActiveFocusChanged: {
                if (!activeFocus) hasKeyboardFocus = false
            }
            onEntered: isHovered = true
            onExited: {
                isHovered = false
                root.isCardPressed = false
            }
            onPressed: {
                hasKeyboardFocus = false
                root.isCardPressed = true
                root.pressed()
            }
            onReleased: {
                root.isCardPressed = false
            }
            onCanceled: {
                isHovered = false
                root.isCardPressed = false
            }
            onClicked: {
                isHovered = false
                root._activateCard()
            }
            Keys.onReturnPressed: {
                hasKeyboardFocus = true
                if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                root._activateCard()
            }
            Keys.onSpacePressed: {
                hasKeyboardFocus = true
                if (!activeFocus) forceActiveFocus(Qt.TabFocusReason)
                root._activateCard()
            }
        }

        Column {
            id: mainColumn
            width: parent.width
            spacing: 0
            z: 1

            Image {
                visible: root.hasMedia
                width: parent.width
                height: root.mediaHeight
                source: root.mediaSource
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                cache: true
            }

            Column {
                id: bodyColumn
                visible: root.hasTextBlock || root.hasLeading || root.hasHeaderMeta
                x: root.padding
                topPadding: root.padding
                width: Math.max(0, parent.width - root.padding * 2)
                spacing: DaixToken.dp(4)
                Row {
                width: parent.width
                spacing: DaixToken.dp(12)
                layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
                Item {
                visible: root.hasLeading
                width: DaixToken.dp(40)
                height: DaixToken.dp(40)
                anchors.verticalCenter: parent.verticalCenter
                Rectangle {
                visible: root.avatar !== ""
                anchors.fill: parent
                radius: width * 0.5
                color: root.checked ? DaixTheme.primary : DaixTheme.primaryContainer
                Text {
                anchors.centerIn: parent
                text: root.avatar.length > 0 ? root.avatar.charAt(0).toUpperCase() : ""
                color: root.checked ? DaixTheme.onPrimary : DaixTheme.onPrimaryContainer
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.titleSmall.pixelSize
                font.weight: DaixType.titleSmall.emphasizedWeight
                }
                }
                DaixIcon {
                visible: root.avatar === "" && root.icon !== ""
                anchors.centerIn: parent
                size: DaixToken.dp(24)
                source: root._isIconUrl(root.icon) ? root.icon : ""
                glyph: root._isIconUrl(root.icon) ? "" : root.icon
                color: root.fgColor
                reduceMotion: root.reduceMotion
                }
                }
                Column {
                width: Math.max(
                0,
                parent.width
                - (root.hasLeading ? DaixToken.dp(52) : 0)
                - (root.hasHeaderMeta ? metaText.implicitWidth + DaixToken.dp(12) : 0)
                )
                anchors.verticalCenter: parent.verticalCenter
                spacing: DaixToken.dp(2)
                Text {
                visible: root.headline !== ""
                width: parent.width
                text: root.headline
                color: root.fgColor
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.titleMedium.pixelSize
                font.weight: root.checked
                ? DaixType.titleMedium.emphasizedWeight
                : DaixType.titleMedium.fontWeight
                font.letterSpacing: root.checked
                ? DaixType.titleMedium.emphasizedLetterSpacing
                : DaixType.titleMedium.letterSpacing
                elide: Text.ElideRight
                }
                Text {
                visible: root.subhead !== ""
                width: parent.width
                text: root.subhead
                color: root.subFgColor
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodyMedium.pixelSize
                font.weight: DaixType.bodyMedium.fontWeight
                font.letterSpacing: DaixType.bodyMedium.letterSpacing
                elide: Text.ElideRight
                }
                }
                Text {
                id: metaText
                visible: root.hasHeaderMeta
                anchors.verticalCenter: parent.verticalCenter
                text: root.meta
                color: root.subFgColor
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.labelMedium.pixelSize
                font.weight: DaixType.labelMedium.fontWeight
                font.letterSpacing: DaixType.labelMedium.letterSpacing
                }
                }
                Text {
                visible: root.supportingText !== ""
                width: parent.width
                topPadding: (root.headline !== "" || root.subhead !== "" || root.hasLeading) ? DaixToken.dp(4) : 0
                text: root.supportingText
                color: root.subFgColor
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodyMedium.pixelSize
                font.weight: DaixType.bodyMedium.fontWeight
                font.letterSpacing: root.checked
                ? DaixType.bodyMedium.emphasizedLetterSpacing
                : DaixType.bodyMedium.letterSpacing
                wrapMode: Text.WordWrap
                maximumLineCount: 3
                elide: Text.ElideRight
                }
                }
                // Симметричный отступ сверху перед свободным контентом
                Item {
                visible: root.hasCustomContent
                width: 1
                height: root.customTopSpacing
                }
                // Свободный слот внутреннего содержимого с расчётом высоты по детям
                Item {
                id: customContentContainer
                visible: root.hasCustomContent
                x: root.padding
                width: Math.max(0, parent.width - root.padding * 2)
                implicitHeight: childrenRect.height
                height: implicitHeight
                }
                }
                }
                }
