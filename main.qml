import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.12

Window {
    id: root
    width: 440
    height: 920
    visible: true
    title: qsTr("Daix M3 Expressive - Pure M3E Gallery")
    color: "#fef7ff" // M3 Surface

    // Единый опциональный токен шрифта на уровне галереи (сами компоненты не хардкодят его)
    property string galleryFont: ""

    // --- 1. M3E TOP APP BAR ---
    Rectangle {
        id: topAppBar
        width: parent.width
        height: 64
        color: "#fef7ff"
        z: 10

        property string titleText: qsTr("Daix M3E Pure")

        Row {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 12

            Rectangle {
                width: 40
                height: 40
                radius: 20
                color: "transparent"
                anchors.verticalCenter: parent.verticalCenter

                Text {
                    anchors.centerIn: parent
                    text: "☰"
                    font.pixelSize: 20
                    color: "#1d1b20"
                }
            }

            Text {
                text: topAppBar.titleText
                font.family: root.galleryFont
                font.pixelSize: 22
                font.weight: Font.Bold
                color: "#1d1b20"
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    ScrollView {
        anchors.top: topAppBar.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        contentWidth: availableWidth
        contentHeight: mainColumn.height + 140
        clip: true

        Column {
            id: mainColumn
            width: root.width - 32
            x: 16
            y: 12
            spacing: 24

            // --- ЗАГОЛОВОК ГАЛЕРЕИ ---
            Column {
                width: parent.width
                spacing: 4

                Text {
                    text: qsTr("Material 3 Expressive")
                    font.family: root.galleryFont
                    font.pixelSize: 32
                    font.weight: Font.Bold
                    color: "#1d1b20"
                }
                Text {
                    text: qsTr("Каноничные компоненты M3E на чистом QtQuick 2.12+")
                    font.family: root.galleryFont
                    font.pixelSize: 14
                    color: "#49454f"
                }
            }

            // --- 2. M3E CONNECTED BUTTON GROUP ---
            Row {
                id: m3ButtonGroup
                width: parent.width
                height: 48
                spacing: 4

                property int selectedIndex: 0
                property var labels: [qsTr("Дизайн"), qsTr("Код"), qsTr("Архив")]
                property string fontFamily: root.galleryFont

                Repeater {
                    model: m3ButtonGroup.labels
                    delegate: Rectangle {
                        id: segBtn
                        readonly property bool isSelected: m3ButtonGroup.selectedIndex === index
                        readonly property real btnWidth: (m3ButtonGroup.width - m3ButtonGroup.spacing * (m3ButtonGroup.labels.length - 1)) / m3ButtonGroup.labels.length

                        width: btnWidth
                        height: 48
                        color: isSelected ? "#6750a4" : "#ece6f0"
                        radius: segMouse.pressed ? 10 : (isSelected ? 24 : 12)

                        Behavior on radius {
                            SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 }
                        }
                        Behavior on color {
                            ColorAnimation { duration: 140 }
                        }

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.family: m3ButtonGroup.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.DemiBold
                            color: segBtn.isSelected ? "#ffffff" : "#49454f"
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }

                        MouseArea {
                            id: segMouse
                            anchors.fill: parent
                            onClicked: m3ButtonGroup.selectedIndex = index
                        }
                    }
                }
            }

            // --- 3. M3E SURFACE CARD ---
            Rectangle {
                id: m3SurfaceCard
                width: parent.width
                height: cardCol.implicitHeight + 40
                color: "#f7f2fa"
                radius: 28
                border.color: "#cac4d0"
                border.width: 1

                property string titleText: qsTr("Expressive Surface Card")
                property string bodyText: qsTr("Карточка со скруглением 28dp (Extra Large) и поверхностью Surface Container Low.")
                property string fontFamily: root.galleryFont

                Column {
                    id: cardCol
                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 8

                    Text {
                        text: m3SurfaceCard.titleText
                        font.family: m3SurfaceCard.fontFamily
                        font.pixelSize: 20
                        font.weight: Font.Bold
                        color: "#1d1b20"
                    }
                    Text {
                        text: m3SurfaceCard.bodyText
                        font.family: m3SurfaceCard.fontFamily
                        font.pixelSize: 14
                        color: "#49454f"
                        wrapMode: Text.WordWrap
                        width: parent.width
                    }
                }
            }

            // --- 4. M3E SWITCH (Плавный ход через centerX без дёрганий) ---
            Rectangle {
                id: switchCard
                width: parent.width
                height: 72
                color: "#f7f2fa"
                radius: 24
                border.color: "#cac4d0"
                border.width: 1

                property bool checked: true
                property string labelText: qsTr("Переключатель M3E")
                property string fontFamily: root.galleryFont

                Text {
                    text: switchCard.labelText
                    font.family: switchCard.fontFamily
                    font.pixelSize: 16
                    font.weight: Font.Medium
                    color: "#1d1b20"
                    anchors.left: parent.left
                    anchors.leftMargin: 20
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    id: m3SwitchTrack
                    width: 52
                    height: 32
                    radius: 16
                    anchors.right: parent.right
                    anchors.rightMargin: 20
                    anchors.verticalCenter: parent.verticalCenter

                    color: switchCard.checked ? "#6750a4" : "#e6e0eb"
                    border.color: switchCard.checked ? "#6750a4" : "#79747e"
                    border.width: 2

                    Behavior on color { ColorAnimation { duration: 120 } }
                    Behavior on border.color { ColorAnimation { duration: 120 } }

                    Rectangle {
                        id: m3SwitchThumb
                        readonly property real targetSize: switchMouse.pressed ? 28 : (switchCard.checked ? 24 : 16)
                        property real centerX: switchCard.checked ? 36 : 16

                        width: targetSize
                        height: targetSize
                        radius: width / 2
                        anchors.verticalCenter: parent.verticalCenter
                        x: centerX - width / 2

                        color: switchCard.checked ? "#ffffff" : "#79747e"

                        Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Behavior on height { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Behavior on centerX { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 100 } }
                    }

                    MouseArea {
                        id: switchMouse
                        anchors.fill: parent
                        anchors.margins: -8
                        onClicked: switchCard.checked = !switchCard.checked
                    }
                }
            }

            // --- 5. M3E MORPHING BUTTONS (Filled, Tonal, Outlined) ---
            Row {
                width: parent.width
                spacing: 10

                Rectangle {
                    width: (parent.width - 20) / 3
                    height: 48
                    color: "#6750a4"
                    radius: filledM.pressed ? 12 : 24
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("Filled")
                        font.family: root.galleryFont
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                    }
                    MouseArea { id: filledM; anchors.fill: parent }
                    Behavior on radius { SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 } }
                }

                Rectangle {
                    width: (parent.width - 20) / 3
                    height: 48
                    color: "#e8def8"
                    radius: tonalM.pressed ? 12 : 24
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("Tonal")
                        font.family: root.galleryFont
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: "#1d192b"
                    }
                    MouseArea { id: tonalM; anchors.fill: parent }
                    Behavior on radius { SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 } }
                }

                Rectangle {
                    width: (parent.width - 20) / 3
                    height: 48
                    color: "transparent"
                    border.color: "#79747e"
                    border.width: 1
                    radius: outM.pressed ? 12 : 24
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("Outlined")
                        font.family: root.galleryFont
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: "#6750a4"
                    }
                    MouseArea { id: outM; anchors.fill: parent }
                    Behavior on radius { SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 } }
                }
            }

            // --- 6. M3E SPLIT BUTTON (Canvas с раздельными радиусами углов) ---
            Row {
                id: m3SplitRow
                width: parent.width
                height: 48
                spacing: 2

                property bool leftPressed: false
                property bool rightPressed: false
                property string actionText: qsTr("Split Action")
                property string fontFamily: root.galleryFont

                Canvas {
                    id: splitLeftCanvas
                    width: parent.width - 54
                    height: parent.height
                    property real outerR: m3SplitRow.leftPressed ? 12 : 24
                    property real innerR: 4

                    onOuterRChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        var w = width, h = height;
                        var rL = outerR, rR = innerR;

                        ctx.beginPath();
                        ctx.moveTo(rL, 0);
                        ctx.lineTo(w - rR, 0);
                        ctx.quadraticCurveTo(w, 0, w, rR);
                        ctx.lineTo(w, h - rR);
                        ctx.quadraticCurveTo(w, h, w - rR, h);
                        ctx.lineTo(rL, h);
                        ctx.quadraticCurveTo(0, h, 0, h - rL);
                        ctx.lineTo(0, rL);
                        ctx.quadraticCurveTo(0, 0, rL, 0);
                        ctx.closePath();

                        ctx.fillStyle = "#6750a4";
                        ctx.fill();
                    }

                    Behavior on outerR {
                        SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: m3SplitRow.actionText
                        font.family: m3SplitRow.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: "#ffffff"
                    }

                    MouseArea {
                        anchors.fill: parent
                        onPressed: m3SplitRow.leftPressed = true
                        onReleased: m3SplitRow.leftPressed = false
                        onCanceled: m3SplitRow.leftPressed = false
                    }
                }

                Canvas {
                    id: splitRightCanvas
                    width: 52
                    height: parent.height
                    property real outerR: m3SplitRow.rightPressed ? 12 : 24
                    property real innerR: 4

                    onOuterRChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d");
                        ctx.reset();
                        var w = width, h = height;
                        var rL = innerR, rR = outerR;

                        ctx.beginPath();
                        ctx.moveTo(rL, 0);
                        ctx.lineTo(w - rR, 0);
                        ctx.quadraticCurveTo(w, 0, w, rR);
                        ctx.lineTo(w, h - rR);
                        ctx.quadraticCurveTo(w, h, w - rR, h);
                        ctx.lineTo(rL, h);
                        ctx.quadraticCurveTo(0, h, 0, h - rL);
                        ctx.lineTo(0, rL);
                        ctx.quadraticCurveTo(0, 0, rL, 0);
                        ctx.closePath();

                        ctx.fillStyle = "#6750a4";
                        ctx.fill();
                    }

                    Behavior on outerR {
                        SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "▾"
                        font.pixelSize: 18
                        color: "#ffffff"
                    }

                    MouseArea {
                        anchors.fill: parent
                        onPressed: m3SplitRow.rightPressed = true
                        onReleased: m3SplitRow.rightPressed = false
                        onCanceled: m3SplitRow.rightPressed = false
                    }
                }
            }

            // --- 7. M3E FILTER CHIPS (Морфинг 8dp <-> 18dp) ---
            Row {
                id: m3FilterChips
                width: parent.width
                spacing: 10

                property var items: [qsTr("Qt 5.12+"), qsTr("QML Pure"), qsTr("M3E Spec")]
                property string fontFamily: root.galleryFont

                Repeater {
                    model: m3FilterChips.items
                    delegate: Rectangle {
                        property bool selected: index === 0
                        height: 36
                        width: chipRow.implicitWidth + 28
                        color: selected ? "#e8def8" : "transparent"
                        border.color: selected ? "transparent" : "#79747e"
                        border.width: 1
                        radius: selected ? 18 : 8

                        Behavior on radius { SpringAnimation { spring: 4.0; damping: 0.45; mass: 0.3 } }
                        Behavior on color { ColorAnimation { duration: 150 } }
                        Behavior on width { NumberAnimation { duration: 150 } }

                        Row {
                            id: chipRow
                            anchors.centerIn: parent
                            spacing: 6
                            Text {
                                visible: selected
                                text: "✓"
                                font.pixelSize: 14
                                color: "#1d192b"
                            }
                            Text {
                                text: modelData
                                font.family: m3FilterChips.fontFamily
                                font.pixelSize: 14
                                font.weight: Font.Medium
                                color: selected ? "#1d192b" : "#49454f"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: selected = !selected
                        }
                    }
                }
            }

            // --- 8. M3E EXPRESSIVE SLIDER (Трек 16dp + вертикальный бегунок 4x44dp) ---
            Item {
                id: sliderBox
                width: parent.width
                height: 44
                property real val: 0.65

                Rectangle {
                    height: 16
                    radius: 8
                    color: "#e8def8"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: sliderHandle.right
                    anchors.leftMargin: 6
                    anchors.right: parent.right
                }

                Rectangle {
                    height: 16
                    radius: 8
                    color: "#6750a4"
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: sliderHandle.left
                    anchors.rightMargin: 6
                }

                Rectangle {
                    id: sliderHandle
                    width: sliderMouse.pressed ? 2 : 4
                    height: 44
                    radius: width / 2
                    color: "#6750a4"
                    x: Math.max(0, Math.min(parent.width - width, sliderBox.val * (parent.width - width)))

                    Behavior on width { NumberAnimation { duration: 100 } }
                }

                MouseArea {
                    id: sliderMouse
                    anchors.fill: parent
                    onPositionChanged: {
                        if (pressed) sliderBox.val = Math.max(0, Math.min(1, mouse.x / width))
                    }
                    onPressed: {
                        sliderBox.val = Math.max(0, Math.min(1, mouse.x / width))
                    }
                }
            }

            // --- 9. M3E CHECKBOX & RADIO BUTTON ---
            Rectangle {
                width: parent.width
                height: 68
                color: "#f7f2fa"
                radius: 20
                border.color: "#cac4d0"
                border.width: 1

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 20
                    anchors.rightMargin: 20
                    spacing: 24

                    Row {
                        spacing: 10
                        anchors.verticalCenter: parent.verticalCenter
                        property bool checked: true

                        Rectangle {
                            width: 22
                            height: 22
                            radius: 4
                            color: parent.checked ? "#6750a4" : "transparent"
                            border.color: parent.checked ? "#6750a4" : "#49454f"
                            border.width: 2
                            anchors.verticalCenter: parent.verticalCenter

                            Text {
                                anchors.centerIn: parent
                                text: "✓"
                                color: "#ffffff"
                                font.pixelSize: 14
                                font.weight: Font.Bold
                                visible: parent.parent.checked
                            }
                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -8
                                onClicked: parent.parent.checked = !parent.parent.checked
                            }
                        }

                        Text {
                            text: qsTr("Checkbox")
                            font.family: root.galleryFont
                            font.pixelSize: 15
                            color: "#1d1b20"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        spacing: 10
                        anchors.verticalCenter: parent.verticalCenter
                        property bool selected: true

                        Rectangle {
                            width: 22
                            height: 22
                            radius: 11
                            color: "transparent"
                            border.color: parent.selected ? "#6750a4" : "#49454f"
                            border.width: 2
                            anchors.verticalCenter: parent.verticalCenter

                            Rectangle {
                                width: parent.parent.selected ? 10 : 0
                                height: width
                                radius: width / 2
                                color: "#6750a4"
                                anchors.centerIn: parent
                                Behavior on width { SpringAnimation { spring: 5.0; damping: 0.45; mass: 0.25 } }
                            }

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -8
                                onClicked: parent.parent.selected = !parent.parent.selected
                            }
                        }

                        Text {
                            text: qsTr("Radio")
                            font.family: root.galleryFont
                            font.pixelSize: 15
                            color: "#1d1b20"
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            // --- 10. M3E OUTLINED TEXT FIELD ---
            Rectangle {
                width: parent.width
                height: 58
                color: "transparent"
                radius: 16
                border.color: textInput.activeFocus ? "#6750a4" : "#79747e"
                border.width: textInput.activeFocus ? 2 : 1

                TextInput {
                    id: textInput
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    verticalAlignment: TextInput.AlignVCenter
                    font.family: root.galleryFont
                    font.pixelSize: 16
                    color: "#1d1b20"
                    text: qsTr("Daix Expressive Input")
                }
            }

            // --- 11. M3E THICK LINEAR PROGRESS WITH GAP (8dp + зазор 4dp) ---
            Item {
                width: parent.width
                height: 8

                Rectangle {
                    id: activeProg
                    width: parent.width * 0.65
                    height: 8
                    radius: 4
                    color: "#6750a4"
                }

                Rectangle {
                    anchors.left: activeProg.right
                    anchors.leftMargin: 4
                    anchors.right: parent.right
                    height: 8
                    radius: 4
                    color: "#e8def8"
                }
            }

            // --- 12. M3E WAVY LINEAR PROGRESS ---
            Canvas {
                id: m3WavyProgress
                width: parent.width
                height: 16
                property real progress: 0.62
                property real phase: 0

                NumberAnimation on phase {
                    from: 0
                    to: Math.PI * 2
                    duration: 1400
                    loops: Animation.Infinite
                    running: true
                }

                onPhaseChanged: requestPaint()
                onProgressChanged: requestPaint()

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.reset();
                    var activeEnd = width * progress;
                    var cy = height / 2;
                    var amp = 3.5;
                    var freq = 0.22;

                    if (activeEnd > 4) {
                        ctx.beginPath();
                        for (var x = 2; x <= activeEnd; x += 2) {
                            var y = cy + Math.sin(x * freq - phase) * amp;
                            if (x === 2) ctx.moveTo(x, y);
                            else ctx.lineTo(x, y);
                        }
                        ctx.strokeStyle = "#6750a4";
                        ctx.lineWidth = 4;
                        ctx.lineCap = "round";
                        ctx.stroke();
                    }

                    var trackStart = activeEnd + 6;
                    if (trackStart < width - 2) {
                        ctx.beginPath();
                        ctx.moveTo(trackStart, cy);
                        ctx.lineTo(width - 2, cy);
                        ctx.strokeStyle = "#e8def8";
                        ctx.lineWidth = 4;
                        ctx.lineCap = "round";
                        ctx.stroke();
                    }
                }
            }

            // --- 13. M3E SHAPE-MORPHING ICON BUTTONS + BADGE + LOADING INDICATOR ---
            Row {
                width: parent.width
                spacing: 16

                // Filled Icon Button
                Rectangle {
                    width: 48
                    height: 48
                    color: "#6750a4"
                    radius: iconFilledMouse.pressed ? 14 : 24

                    Text {
                        anchors.centerIn: parent
                        text: "♥"
                        font.pixelSize: 20
                        color: "#ffffff"
                    }

                    MouseArea { id: iconFilledMouse; anchors.fill: parent }
                    Behavior on radius { SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 } }
                }

                // Tonal Icon Button + Badge
                Item {
                    width: 48
                    height: 48

                    Rectangle {
                        anchors.fill: parent
                        color: "#e8def8"
                        radius: iconTonalMouse.pressed ? 14 : 24

                        Text {
                            anchors.centerIn: parent
                            text: "✉"
                            font.pixelSize: 20
                            color: "#1d192b"
                        }

                        MouseArea { id: iconTonalMouse; anchors.fill: parent }
                        Behavior on radius { SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 } }
                    }

                    Rectangle {
                        width: 18
                        height: 18
                        radius: 9
                        color: "#b3261e"
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.topMargin: -2
                        anchors.rightMargin: -2

                        Text {
                            anchors.centerIn: parent
                            text: "4"
                            font.family: root.galleryFont
                            font.pixelSize: 11
                            font.weight: Font.Bold
                            color: "#ffffff"
                        }
                    }
                }

                // Outlined Icon Button
                Rectangle {
                    width: 48
                    height: 48
                    color: "transparent"
                    border.color: "#79747e"
                    border.width: 1
                    radius: iconOutMouse.pressed ? 14 : 24

                    Text {
                        anchors.centerIn: parent
                        text: "★"
                        font.pixelSize: 20
                        color: "#49454f"
                    }

                    MouseArea { id: iconOutMouse; anchors.fill: parent }
                    Behavior on radius { SpringAnimation { spring: 4.5; damping: 0.45; mass: 0.3 } }
                }

                // M3E Loading Indicator
                Rectangle {
                    id: m3LoadingContainer
                    width: 48
                    height: 48
                    radius: 24
                    color: "#e8def8"

                    property real angleVal: 0
                    property real cornerMorph: 6

                    NumberAnimation on angleVal {
                        from: 0; to: 360; duration: 2400; loops: Animation.Infinite; running: true
                    }

                    SequentialAnimation on cornerMorph {
                        loops: Animation.Infinite
                        running: true
                        NumberAnimation { from: 4; to: 14; duration: 600; easing.type: Easing.InOutQuad }
                        NumberAnimation { from: 14; to: 4; duration: 600; easing.type: Easing.InOutQuad }
                    }

                    Rectangle {
                        width: 24
                        height: 24
                        anchors.centerIn: parent
                        color: "#6750a4"
                        radius: m3LoadingContainer.cornerMorph
                        rotation: m3LoadingContainer.angleVal
                    }
                }
            }

            // --- 14. M3E SEARCH BAR (Капсула 28dp) ---
            Rectangle {
                id: m3SearchBar
                width: parent.width
                height: 56
                radius: 28
                color: "#ece6f0"

                property string placeholderText: qsTr("Поиск по компонентам...")
                property string fontFamily: root.galleryFont

                Row {
                    anchors.fill: parent
                    anchors.leftMargin: 18
                    anchors.rightMargin: 18
                    spacing: 12

                    Text {
                        text: "⌕"
                        font.pixelSize: 20
                        color: "#49454f"
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    TextInput {
                        id: searchField
                        width: parent.width - 44
                        anchors.verticalCenter: parent.verticalCenter
                        font.family: m3SearchBar.fontFamily
                        font.pixelSize: 16
                        color: "#1d1b20"
                        clip: true

                        Text {
                            text: m3SearchBar.placeholderText
                            font.family: m3SearchBar.fontFamily
                            font.pixelSize: 16
                            color: "#49454f"
                            visible: !searchField.text && !searchField.activeFocus
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
            }

            // --- 15. M3E MULTI-BROWSE CAROUSEL ---
            Row {
                id: m3Carousel
                width: parent.width
                height: 168
                spacing: 8

                property int activeItem: 0
                property var palette: ["#d0bcff", "#ccc2dc", "#efb8c8"]

                Repeater {
                    model: 3
                    delegate: Rectangle {
                        readonly property bool isHero: m3Carousel.activeItem === index
                        readonly property bool isMedium: (m3Carousel.activeItem + 1) % 3 === index
                        readonly property real availW: m3Carousel.width - 16

                        width: isHero ? availW * 0.58 : (isMedium ? availW * 0.28 : availW * 0.14)
                        height: parent.height
                        radius: 28
                        color: m3Carousel.palette[index]

                        Behavior on width {
                            SpringAnimation { spring: 3.6; damping: 0.48; mass: 0.35; epsilon: 0.25 }
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: m3Carousel.activeItem = index
                        }
                    }
                }
            }

            // --- 16. M3E NAVIGATION RAIL ---
            Rectangle {
                id: m3NavRail
                width: 96
                height: 260
                color: "#f7f2fa"
                radius: 24
                border.color: "#cac4d0"
                border.width: 1

                property int railIndex: 0
                property var icons: ["⌂", "★", "⚙"]

                Column {
                    anchors.fill: parent
                    anchors.topMargin: 16
                    anchors.bottomMargin: 16
                    spacing: 12

                    Rectangle {
                        width: 56
                        height: 56
                        radius: 16
                        color: "#e8def8"
                        anchors.horizontalCenter: parent.horizontalCenter

                        Text {
                            anchors.centerIn: parent
                            text: "≡"
                            font.pixelSize: 22
                            color: "#1d192b"
                        }
                    }

                    Column {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 12

                        Repeater {
                            model: m3NavRail.icons
                            delegate: Item {
                                width: 64
                                height: 52

                                Rectangle {
                                    width: 56
                                    height: 32
                                    radius: 16
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    color: m3NavRail.railIndex === index ? "#e8def8" : "transparent"

                                    Text {
                                        anchors.centerIn: parent
                                        text: modelData
                                        font.pixelSize: 18
                                        color: m3NavRail.railIndex === index ? "#1d192b" : "#49454f"
                                    }

                                    Behavior on color { ColorAnimation { duration: 130 } }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: m3NavRail.railIndex = index
                                }
                            }
                        }
                    }
                }
            }

            // --- 17. M3E DIALOG (Анимация раскрытия + свойства без хардкода) ---
            Item {
                id: m3DialogHost
                width: parent.width
                height: opened ? dialogBox.height : 0
                visible: opened || dialogBox.opacity > 0.01

                property bool opened: true
                property string titleText: qsTr("Подтвердить действие?")
                property string bodyText: qsTr("Компоненты соответствуют спецификации M3E.")
                property string cancelText: qsTr("Отмена")
                property string confirmText: qsTr("ОК")
                property string fontFamily: root.galleryFont

                function open()  { opened = true; }
                function close() { opened = false; }

                Behavior on height {
                    SpringAnimation { spring: 3.8; damping: 0.46; mass: 0.35; epsilon: 0.25 }
                }

                Rectangle {
                    id: dialogBox
                    width: parent.width
                    height: dialogContent.implicitHeight + 48
                    color: "#ece6f0"
                    radius: 28
                    border.color: "#cac4d0"
                    border.width: 1

                    opacity: m3DialogHost.opened ? 1.0 : 0.0
                    scale: m3DialogHost.opened ? 1.0 : 0.92
                    transformOrigin: Item.Center

                    Behavior on opacity {
                        NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
                    }
                    Behavior on scale {
                        SpringAnimation { spring: 4.2; damping: 0.48; mass: 0.3; epsilon: 0.01 }
                    }

                    Column {
                        id: dialogContent
                        width: parent.width - 48
                        x: 24
                        y: 24
                        spacing: 16

                        Text {
                            visible: text.length > 0
                            text: m3DialogHost.titleText
                            font.family: m3DialogHost.fontFamily
                            font.pixelSize: 22
                            font.weight: Font.Bold
                            color: "#1d1b20"
                            width: parent.width
                            wrapMode: Text.WordWrap
                        }

                        Text {
                            visible: text.length > 0
                            text: m3DialogHost.bodyText
                            font.family: m3DialogHost.fontFamily
                            font.pixelSize: 14
                            color: "#49454f"
                            width: parent.width
                            wrapMode: Text.WordWrap
                        }

                        Row {
                            anchors.right: parent.right
                            spacing: 8

                            Rectangle {
                                visible: m3DialogHost.cancelText.length > 0
                                height: 40
                                width: cancelTxt.implicitWidth + 24
                                radius: 20
                                color: "transparent"

                                Text {
                                    id: cancelTxt
                                    anchors.centerIn: parent
                                    text: m3DialogHost.cancelText
                                    font.family: m3DialogHost.fontFamily
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    color: "#6750a4"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: m3DialogHost.close()
                                }
                            }

                            Rectangle {
                                visible: m3DialogHost.confirmText.length > 0
                                height: 40
                                width: okTxt.implicitWidth + 24
                                radius: 20
                                color: "#6750a4"

                                Text {
                                    id: okTxt
                                    anchors.centerIn: parent
                                    text: m3DialogHost.confirmText
                                    font.family: m3DialogHost.fontFamily
                                    font.pixelSize: 14
                                    font.weight: Font.DemiBold
                                    color: "#ffffff"
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: m3DialogHost.close()
                                }
                            }
                        }
                    }
                }
            }

            // --- 18. M3E MODAL BOTTOM SHEET (Раскрытие снизу вверх) ---
            Item {
                id: m3SheetHost
                width: parent.width
                height: expanded ? sheetBody.height : 0
                clip: true

                property bool expanded: true
                property string titleText: qsTr("Modal Bottom Sheet")
                property string bodyText: qsTr("Нижняя шторка с drag handle 32x4dp и раскрытием снизу вверх.")
                property string fontFamily: root.galleryFont

                Behavior on height {
                    SpringAnimation { spring: 3.8; damping: 0.45; mass: 0.35; epsilon: 0.25 }
                }

                Item {
                    id: sheetBody
                    width: parent.width
                    height: 168
                    y: m3SheetHost.expanded ? 0 : height

                    Behavior on y {
                        SpringAnimation { spring: 3.8; damping: 0.45; mass: 0.35; epsilon: 0.25 }
                    }

                    Canvas {
                        anchors.fill: parent
                        property real topR: 28

                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.reset();
                            var w = width, h = height, r = topR;

                            ctx.beginPath();
                            ctx.moveTo(r, 0);
                            ctx.lineTo(w - r, 0);
                            ctx.quadraticCurveTo(w, 0, w, r);
                            ctx.lineTo(w, h);
                            ctx.lineTo(0, h);
                            ctx.lineTo(0, r);
                            ctx.quadraticCurveTo(0, 0, r, 0);
                            ctx.closePath();

                            ctx.fillStyle = "#f7f2fa";
                            ctx.fill();
                            ctx.strokeStyle = "#cac4d0";
                            ctx.lineWidth = 1;
                            ctx.stroke();
                        }
                    }

                    Rectangle {
                        width: 32
                        height: 4
                        radius: 2
                        color: "#79747e"
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: 12

                        MouseArea {
                            anchors.fill: parent
                            anchors.margins: -10
                            onClicked: m3SheetHost.expanded = !m3SheetHost.expanded
                        }
                    }

                    Column {
                        anchors.fill: parent
                        anchors.topMargin: 28
                        anchors.leftMargin: 20
                        anchors.rightMargin: 20
                        spacing: 12

                        Text {
                            visible: text.length > 0
                            text: m3SheetHost.titleText
                            font.family: m3SheetHost.fontFamily
                            font.pixelSize: 18
                            font.weight: Font.Bold
                            color: "#1d1b20"
                        }

                        Text {
                            visible: text.length > 0
                            text: m3SheetHost.bodyText
                            font.family: m3SheetHost.fontFamily
                            font.pixelSize: 14
                            color: "#49454f"
                            width: parent.width
                            wrapMode: Text.WordWrap
                        }
                    }
                }
            }

            // --- 19. M3E CLASSIC SEGMENTED BUTTON ---
            Row {
                id: m3ClassicSegmented
                width: parent.width
                height: 40
                spacing: 0

                property int currentSegment: 0
                property var items: [qsTr("День"), qsTr("Неделя"), qsTr("Месяц")]
                property string fontFamily: root.galleryFont
                readonly property int count: items.length > 0 ? items.length : 1
                readonly property real segW: width / count

                Repeater {
                    model: m3ClassicSegmented.items
                    delegate: Canvas {
                        id: segCell
                        width: m3ClassicSegmented.segW
                        height: m3ClassicSegmented.height

                        readonly property bool active: m3ClassicSegmented.currentSegment === index
                        readonly property bool isFirst: index === 0
                        readonly property bool isLast: index === m3ClassicSegmented.count - 1
                        readonly property real outerRadius: 20

                        onActiveChanged: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d");
                            ctx.reset();
                            var w = width, h = height;
                            var rL = isFirst ? outerRadius : 0;
                            var rR = isLast ? outerRadius : 0;

                            ctx.beginPath();
                            ctx.moveTo(rL, 0);
                            ctx.lineTo(w - rR, 0);
                            if (rR > 0) ctx.quadraticCurveTo(w, 0, w, rR);
                            else ctx.lineTo(w, 0);
                            ctx.lineTo(w, h - rR);
                            if (rR > 0) ctx.quadraticCurveTo(w, h, w - rR, h);
                            else ctx.lineTo(w, h);
                            ctx.lineTo(rL, h);
                            if (rL > 0) ctx.quadraticCurveTo(0, h, 0, h - rL);
                            else ctx.lineTo(0, h);
                            ctx.lineTo(0, rL);
                            if (rL > 0) ctx.quadraticCurveTo(0, 0, rL, 0);
                            else ctx.lineTo(0, 0);
                            ctx.closePath();

                            ctx.fillStyle = active ? "#e8def8" : "transparent";
                            ctx.fill();

                            ctx.strokeStyle = "#79747e";
                            ctx.lineWidth = 1;
                            ctx.stroke();
                        }

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.family: m3ClassicSegmented.fontFamily
                            font.pixelSize: 14
                            font.weight: Font.Medium
                            color: segCell.active ? "#1d192b" : "#49454f"
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: m3ClassicSegmented.currentSegment = index
                        }
                    }
                }
            }

            // --- 20. M3E SNACKBAR ---
            Rectangle {
                id: m3Snackbar
                width: parent.width
                height: 48
                radius: 12
                color: "#322f35"

                property string messageText: qsTr("Изменения сохранены")
                property string actionText: qsTr("Отменить")
                property string fontFamily: root.galleryFont

                Text {
                    anchors.left: parent.left
                    anchors.leftMargin: 16
                    anchors.right: snackActionBtn.left
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    text: m3Snackbar.messageText
                    font.family: m3Snackbar.fontFamily
                    font.pixelSize: 14
                    color: "#f5eff7"
                    elide: Text.ElideRight
                }

                Rectangle {
                    id: snackActionBtn
                    visible: m3Snackbar.actionText.length > 0
                    height: 36
                    width: snackActionLbl.implicitWidth + 16
                    radius: 18
                    color: "transparent"
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        id: snackActionLbl
                        anchors.centerIn: parent
                        text: m3Snackbar.actionText
                        font.family: m3Snackbar.fontFamily
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        color: "#d0bcff"
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: console.log("Snackbar action")
                    }
                }
            }
        }
    }

    // --- 21. M3E FLOATING NAVIGATION TOOLBAR + FAB ---
    Row {
        id: bottomDockRow
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 24
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: 12
        z: 10

        Rectangle {
            id: floatingNavBar
            width: 248
            height: 64
            radius: 32
            color: "#ece6f0"
            border.color: "#cac4d0"
            border.width: 1

            property int navIndex: 0
            property var navItems: ["⌂", "★", "⚙"]

            Row {
                anchors.centerIn: parent
                spacing: 8

                Repeater {
                    model: floatingNavBar.navItems
                    delegate: Rectangle {
                        width: 72
                        height: 48
                        radius: 24
                        color: floatingNavBar.navIndex === index ? "#e8def8" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: 22
                            color: floatingNavBar.navIndex === index ? "#1d192b" : "#49454f"
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: floatingNavBar.navIndex = index
                        }
                    }
                }
            }
        }

        Rectangle {
            id: expressiveFab
            width: 64
            height: 64
            radius: fabMouse.pressed ? 32 : 20
            color: "#ffd8e4"

            Text {
                anchors.centerIn: parent
                text: "✦"
                font.pixelSize: 28
                color: "#31111d"
            }

            MouseArea {
                id: fabMouse
                anchors.fill: parent
            }

            Behavior on radius {
                SpringAnimation { spring: 4.0; damping: 0.45; mass: 0.35 }
            }
        }
    }
}
