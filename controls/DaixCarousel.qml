import QtQuick 2.12
import "../core"
import "../necc"

Item {
    id: root

    // Официальные макеты Google Material 3 Carousel:
    // "multiBrowse" | "hero" | "centerAlignedHero" | "uncontained"
    property string variant: "multiBrowse"
    property var model: []
    property int currentIndex: 0
    property int itemSpacing: DaixToken.dp(8)
    property int itemHeight: DaixToken.dp(200)
    property int baseItemWidth: DaixToken.dp(220)
    property int minCollapsedWidth: DaixToken.dp(48)
    property bool snapToItem: true
    property bool showOverlay: true
    property bool reduceMotion: DaixMotion.reduceMotion

    // Ключи ролей
    property string imageRole: "image"
    property string titleRole: "title"
    property string subtitleRole: "subtitle"
    property string disabledRole: "disabled"

    signal itemClicked(int index, var itemData)
    signal currentIndexChangedByUser(int index)

    readonly property int count: {
        if (!model) return 0
        if (model.count !== undefined) return model.count
        if (model.length !== undefined) return model.length
        return 0
    }

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property int resolvedItemHeight: root.itemHeight > 0 ? root.itemHeight : DaixToken.dp(200)
    readonly property real viewportW: root.width > 0 ? root.width : DaixToken.dp(360)
    readonly property real smallKeylineW: Math.max(DaixToken.dp(40), Math.min(DaixToken.dp(56), root.minCollapsedWidth))

    // Базовая ширина Large-карточки по макетам Google M3
    readonly property real largeKeylineW: {
        if (root.variant === "uncontained") {
            return Math.max(DaixToken.dp(96), root.baseItemWidth)
        }
        if (root.count <= 1) {
            return root.viewportW
        }
        if (root.variant === "centerAlignedHero") {
            return Math.max(DaixToken.dp(140), root.viewportW - (root.smallKeylineW + root.itemSpacing) * 2)
        }
        if (root.variant === "hero" || root.count === 2) {
            return Math.max(DaixToken.dp(140), root.viewportW - root.smallKeylineW - root.itemSpacing)
        }
        // "multiBrowse" (3+ элемента): Large + Medium + Small (48..56 dp)
        return Math.max(DaixToken.dp(136), (root.viewportW - root.smallKeylineW - root.itemSpacing * 2) * 0.60)
    }

    readonly property real centerPadW: root.variant === "centerAlignedHero"
        ? Math.max(0, (root.viewportW - root.largeKeylineW) * 0.5)
        : 0

    implicitWidth: DaixToken.dp(360)
    implicitHeight: resolvedItemHeight + DaixToken.dp(8)

    function _itemAt(idx) {
        if (!model || idx < 0 || idx >= count) return null
        if (typeof model.get === "function") return model.get(idx)
        return model[idx]
    }

    function _roleValue(item, role, fallback) {
        if (item === null || item === undefined) return fallback
        if (typeof item === "string" || typeof item === "number") {
            var strVal = String(item)
            if (role === root.imageRole && _isImageUrl(strVal)) return strVal
            if (role === root.titleRole && !_isImageUrl(strVal)) return strVal
            return fallback
        }
        if (item[role] !== undefined) return item[role]
        if (role === "image") {
            if (item.source !== undefined) return item.source
            if (item.icon !== undefined) return item.icon
        }
        if (role === "title") {
            if (item.label !== undefined) return item.label
            if (item.text !== undefined) return item.text
        }
        if (role === "subtitle") {
            if (item.supportingText !== undefined) return item.supportingText
            if (item.caption !== undefined) return item.caption
        }
        return fallback
    }

    function _isItemDisabled(item) {
        return Boolean(_roleValue(item, root.disabledRole, false))
    }

    function _isImageUrl(val) {
        if (!val) return false
        var s = String(val)
        return s.indexOf("://") !== -1
            || s.indexOf("qrc:") === 0
            || s.indexOf("/") === 0
            || s.indexOf("./") === 0
            || s.indexOf("../") === 0
            || s.indexOf(".svg") !== -1
            || s.indexOf(".png") !== -1
            || s.indexOf(".jpg") !== -1
            || s.indexOf(".jpeg") !== -1
            || s.indexOf(".webp") !== -1
    }

    function _targetContentXForIndex(idx) {
        if (root.count <= 0) return carouselView.originX
        var clampedIdx = Math.max(0, Math.min(root.count - 1, idx))
        var step = root.largeKeylineW + root.itemSpacing
        var rawPos = root.centerPadW + clampedIdx * step
        var target = root.variant === "centerAlignedHero"
            ? (rawPos + root.largeKeylineW * 0.5 - root.viewportW * 0.5)
            : rawPos

        var minX = carouselView.originX
        var maxX = Math.max(minX, carouselView.originX + carouselView.contentWidth - carouselView.width)
        if (root.isRtl) {
            var rtlTarget = carouselView.originX + carouselView.contentWidth - root.viewportW - target
            return Math.max(minX, Math.min(maxX, rtlTarget))
        }
        return Math.max(minX, Math.min(maxX, target))
    }

    // Плавная анимация прокрутки при клике на карточку или смене currentIndex (вместо мгновенного прыжка)
    NumberAnimation {
        id: smoothScrollAnim
        target: carouselView
        property: "contentX"
        duration: root.reduceMotion ? 0 : (Number(DaixMotion.duration(DaixMotion.active.spatialDefault)) || 320)
        easing.type: Easing.OutCubic
    }

    function scrollToIndex(idx) {
        if (idx < 0 || idx >= root.count) return
        if (root.currentIndex !== idx) {
            root.currentIndex = idx
            root.currentIndexChangedByUser(idx)
        }
        var destX = _targetContentXForIndex(idx)
        if (root.reduceMotion || carouselView.width <= 0) {
            smoothScrollAnim.stop()
            carouselView.contentX = destX
            return
        }
        smoothScrollAnim.stop()
        smoothScrollAnim.from = carouselView.contentX
        smoothScrollAnim.to = destX
        smoothScrollAnim.start()
    }

    onCurrentIndexChanged: {
        if (root.currentIndex >= 0 && root.currentIndex < root.count) {
            var destX = _targetContentXForIndex(root.currentIndex)
            if (Math.abs(carouselView.contentX - destX) > 1.0) {
                if (root.reduceMotion || carouselView.width <= 0) {
                    carouselView.contentX = destX
                } else {
                    smoothScrollAnim.stop()
                    smoothScrollAnim.from = carouselView.contentX
                    smoothScrollAnim.to = destX
                    smoothScrollAnim.start()
                }
            }
        }
    }

    // Клавиатурная навигация M3 Accessibility (Left / Right / Home / End)
    focus: true
    property bool hasKeyboardFocus: false
    onActiveFocusChanged: if (!activeFocus) hasKeyboardFocus = false

    Keys.onLeftPressed: {
        hasKeyboardFocus = true
        var step = root.isRtl ? 1 : -1
        var nextIdx = Math.max(0, Math.min(root.count - 1, root.currentIndex + step))
        scrollToIndex(nextIdx)
    }
    Keys.onRightPressed: {
        hasKeyboardFocus = true
        var step = root.isRtl ? -1 : 1
        var nextIdx = Math.max(0, Math.min(root.count - 1, root.currentIndex + step))
        scrollToIndex(nextIdx)
    }
    Keys.onPressed: {
        if (event.key === Qt.Key_Home) {
            hasKeyboardFocus = true
            scrollToIndex(0)
            event.accepted = true
        } else if (event.key === Qt.Key_End) {
            hasKeyboardFocus = true
            scrollToIndex(root.count - 1)
            event.accepted = true
        }
    }

    ListView {
        id: carouselView
        anchors.fill: parent
        orientation: ListView.Horizontal
        layoutDirection: root.isRtl ? Qt.RightToLeft : Qt.LeftToRight
        spacing: root.itemSpacing
        clip: true
        //boundsBehavior: Flickable.DragAndBounds
        /*I've commented this, because it calls "Unable to assingn [undefined] to int"*/
        snapMode: root.snapToItem ? ListView.SnapToItem : ListView.NoSnap

        header: Item {
            width: root.centerPadW
            height: 1
        }
        footer: Item {
            width: root.centerPadW
            height: 1
        }
        model: root.model

        onMovementStarted: {
            smoothScrollAnim.stop()
            root.hasKeyboardFocus = false
        }

        onMovementEnded: {
            if (!root.snapToItem || root.count <= 0) return
            var targetX = contentX + (root.variant === "centerAlignedHero" ? width * 0.5 : DaixToken.dp(16))
            var idx = indexAt(targetX, height * 0.5)
            if (idx >= 0 && idx < root.count && root.currentIndex !== idx) {
                root.currentIndex = idx
                root.currentIndexChangedByUser(idx)
            }
        }

        delegate: Item {
            id: carouselCard

            readonly property var rawItem: root._itemAt(index)
            readonly property string itemImage: String(root._roleValue(rawItem, root.imageRole, ""))
            readonly property string itemTitle: String(root._roleValue(rawItem, root.titleRole, ""))
            readonly property string itemSubtitle: String(root._roleValue(rawItem, root.subtitleRole, ""))
            readonly property bool isDisabled: root._isItemDisabled(rawItem)
            readonly property bool isCurrent: root.currentIndex === index

            // Позиция слота относительно видимого окна ListView
            readonly property real viewLeft: x - carouselView.contentX
            readonly property real viewRight: viewLeft + root.largeKeylineW

            // Краевое M3 Keyline-сжатие при пересечении границ окна
            readonly property real maskedW: {
                if (root.variant === "uncontained") return root.largeKeylineW
                if (viewLeft >= 0 && viewRight <= root.viewportW) return root.largeKeylineW
                if (viewLeft >= 0 && viewLeft < root.viewportW && viewRight > root.viewportW) {
                return Math.max(root.smallKeylineW, Math.min(root.largeKeylineW, root.viewportW - viewLeft))
                }
                if (viewLeft < 0 && viewRight > 0) {
                return Math.max(root.smallKeylineW, Math.min(root.largeKeylineW, viewRight))
                }
                return root.smallKeylineW
                }
                // Плавная прозрачность текста по мере раскрытия маски карточки (канон M3 Masking)
                readonly property real textRevealOpacity: Math.max(
                0.0,
                Math.min(1.0, (maskedW - DaixToken.dp(92)) / DaixToken.dp(48))
                )
                width: root.largeKeylineW
                height: carouselView.height
                opacity: isDisabled ? DaixToken.disabledContentOpacity : 1.0
                // Визуальная карточка (работает как маска скругления 28 dp)
                Item {
                id: cardContainer
                x: (root.variant !== "uncontained" && carouselCard.viewLeft < 0 && carouselCard.viewRight > 0)
                ? (parent.width - width)
                : 0
                y: 0
                width: carouselCard.maskedW
                height: parent.height
                clip: true
                DaixRectangle {
                anchors.fill: parent
                fillColor: isCurrent ? DaixTheme.secondaryContainer : DaixTheme.surfaceContainerHigh
                borderColor: (root.hasKeyboardFocus && isCurrent) ? DaixTheme.secondary : "transparent"
                borderWidth: (root.hasKeyboardFocus && isCurrent) ? DaixToken.dp(3) : 0
                stateLayerColor: isCurrent ? DaixTheme.onSecondaryContainer : DaixTheme.onSurface
                stateLayerOpacity: {
                if (isDisabled) return 0.0
                if (cardMouse.pressed) return DaixToken.pressedOpacity
                if (cardMouse.isHovered) return DaixToken.hoverOpacity
                return 0.0
                }
                topLeftRadius: DaixToken.radiusXl
                topRightRadius: DaixToken.radiusXl
                bottomLeftRadius: DaixToken.radiusXl
                bottomRightRadius: DaixToken.radiusXl
                }
                // Изображение фиксированной ширины largeKeylineW — не сплющивается при сжатии маски!
                Image {
                visible: root._isImageUrl(itemImage)
                x: (cardContainer.width - width) * 0.5
                y: 0
                width: root.largeKeylineW
                height: cardContainer.height
                source: root._isImageUrl(itemImage) ? itemImage : ""
                fillMode: Image.PreserveAspectCrop
                smooth: true
                mipmap: true
                cache: true
                }
                // Текстовый слой фиксированной ширины largeKeylineW (маскируется краем карточки, текст не режется!)
                Item {
                visible: root.showOverlay && (itemTitle !== "" || itemSubtitle !== "") && carouselCard.textRevealOpacity > 0.01
                x: root.isRtl ? (cardContainer.width - width) : 0
                y: 0
                width: root.largeKeylineW
                height: cardContainer.height
                opacity: carouselCard.textRevealOpacity
                // Мягкий градиент снизу под текст (канон M3 Carousel)
                Rectangle {
                visible: root._isImageUrl(itemImage)
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: Math.min(parent.height * 0.65, overlayColumn.implicitHeight + DaixToken.dp(40))
                gradient: Gradient {
                GradientStop { position: 0.0; color: "transparent" }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 0.68) }
                }
                }
                Column {
                id: overlayColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: DaixToken.dp(16)
                spacing: DaixToken.dp(2)
                Text {
                visible: itemTitle !== ""
                width: parent.width
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                text: itemTitle
                color: root._isImageUrl(itemImage)
                ? "#FFFFFF"
                : (isCurrent ? DaixTheme.onSecondaryContainer : DaixTheme.onSurface)
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.titleMedium.pixelSize
                font.weight: isCurrent
                ? DaixType.titleMedium.emphasizedWeight
                : DaixType.titleMedium.fontWeight
                font.letterSpacing: isCurrent
                ? DaixType.titleMedium.emphasizedLetterSpacing
                : DaixType.titleMedium.letterSpacing
                elide: Text.ElideRight
                }
                Text {
                visible: itemSubtitle !== ""
                width: parent.width
                horizontalAlignment: root.isRtl ? Text.AlignRight : Text.AlignLeft
                text: itemSubtitle
                color: root._isImageUrl(itemImage)
                ? Qt.rgba(1, 1, 1, 0.85)
                : (isCurrent ? DaixTheme.onSecondaryContainer : DaixTheme.onSurfaceVariant)
                font.family: DaixType.bodyFamily
                font.pixelSize: DaixType.bodySmall.pixelSize
                font.weight: DaixType.bodySmall.fontWeight
                font.letterSpacing: DaixType.bodySmall.letterSpacing
                elide: Text.ElideRight
                }
                }
                }
                }
                MouseArea {
                id: cardMouse
                anchors.fill: cardContainer
                enabled: !isDisabled
                hoverEnabled: true
                property bool isHovered: false
                onEntered: isHovered = true
                onExited: isHovered = false
                onCanceled: isHovered = false
                onClicked: {
                isHovered = false
                root.hasKeyboardFocus = false
                root.scrollToIndex(index)
                root.itemClicked(index, rawItem)
                }
                }
                }
                }
                }
