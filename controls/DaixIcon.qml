import QtQuick 2.12
import QtGraphicalEffects 1.12
import "../core"

Item {
    id: root

    property bool enabled: true
    property bool reduceMotion: DaixMotion.reduceMotion
    property bool mirrorInRtl: false

    property url source: ""
    property string glyph: ""
    property string glyphFontFamily: ""
    property int size: DaixToken.dp(24)

    property color color: DaixTheme.onSurface
    property alias tint: root.color
    property alias tintColor: root.color

    readonly property bool isRtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property bool shouldMirror: root.mirrorInRtl && root.isRtl
    readonly property bool hasImage: root.source.toString() !== ""
    readonly property bool hasGlyph: !hasImage && root.glyph !== ""

    implicitWidth: root.size
    implicitHeight: root.size
    width: root.size
    height: root.size
    opacity: root.enabled ? 1.0 : DaixToken.disabledContentOpacity

    transform: Scale {
        origin.x: root.width * 0.5
        origin.y: root.height * 0.5
        xScale: root.shouldMirror ? -1 : 1
        yScale: 1
    }

    Image {
        id: iconImage
        anchors.fill: parent
        visible: false
        source: root.source
        sourceSize: Qt.size(root.size, root.size)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        cache: true
    }

    ColorOverlay {
        id: iconTintOverlay
        anchors.fill: parent
        visible: root.hasImage && iconImage.status === Image.Ready
        source: iconImage
        color: root.color
        cached: true
    }

    Text {
        id: iconGlyph
        anchors.centerIn: parent
        visible: root.hasGlyph
        text: root.glyph
        color: root.color
        font.family: root.glyphFontFamily !== "" ? root.glyphFontFamily : DaixType.bodyFamily
        font.pixelSize: root.size
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}