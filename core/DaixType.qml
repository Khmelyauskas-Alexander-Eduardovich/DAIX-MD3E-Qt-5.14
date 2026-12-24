pragma Singleton
import QtQuick 2.12

QtObject {
    id: type

    property string displayFamily: "Ubuntu"
    property string bodyFamily: "Ubuntu"

    function _makeStyle(pixelSize, lineHeight, fontWeight, letterSpacing, emphasizedWeight, emphasizedLetterSpacing) {
        return {
            pixelSize: pixelSize,
            lineHeight: lineHeight,
            fontWeight: fontWeight,
            letterSpacing: letterSpacing,
            emphasizedWeight: emphasizedWeight,
            emphasizedLetterSpacing: emphasizedLetterSpacing
        }
    }

    function _makeEmphasizedStyle(baseStyle) {
        return {
            pixelSize: baseStyle.pixelSize,
            lineHeight: baseStyle.lineHeight,
            fontWeight: baseStyle.emphasizedWeight,
            letterSpacing: baseStyle.emphasizedLetterSpacing,
            emphasizedWeight: baseStyle.emphasizedWeight,
            emphasizedLetterSpacing: baseStyle.emphasizedLetterSpacing
        }
    }

    // --- 15 базовых стилей ---
    readonly property var displayLarge: _makeStyle(
        DaixToken.sp(57), DaixToken.dp(64), Font.Normal, DaixToken.sp(-0.25), Font.Medium, DaixToken.sp(-0.35)
    )
    readonly property var displayMedium: _makeStyle(
        DaixToken.sp(45), DaixToken.dp(52), Font.Normal, DaixToken.sp(0.0), Font.Medium, DaixToken.sp(-0.15)
    )
    readonly property var displaySmall: _makeStyle(
        DaixToken.sp(36), DaixToken.dp(44), Font.Normal, DaixToken.sp(0.0), Font.Medium, DaixToken.sp(-0.1)
    )

    readonly property var headlineLarge: _makeStyle(
        DaixToken.sp(32), DaixToken.dp(40), Font.Normal, DaixToken.sp(0.0), Font.Medium, DaixToken.sp(-0.1)
    )
    readonly property var headlineMedium: _makeStyle(
        DaixToken.sp(28), DaixToken.dp(36), Font.Normal, DaixToken.sp(0.0), Font.Medium, DaixToken.sp(-0.1)
    )
    readonly property var headlineSmall: _makeStyle(
        DaixToken.sp(24), DaixToken.dp(32), Font.Normal, DaixToken.sp(0.0), Font.Medium, DaixToken.sp(-0.05)
    )

    readonly property var titleLarge: _makeStyle(
        DaixToken.sp(22), DaixToken.dp(28), Font.Normal, DaixToken.sp(0.0), Font.Medium, DaixToken.sp(-0.05)
    )
    readonly property var titleMedium: _makeStyle(
        DaixToken.sp(16), DaixToken.dp(24), Font.Medium, DaixToken.sp(0.15), Font.DemiBold, DaixToken.sp(0.05)
    )
    readonly property var titleSmall: _makeStyle(
        DaixToken.sp(14), DaixToken.dp(20), Font.Medium, DaixToken.sp(0.1), Font.DemiBold, DaixToken.sp(0.0)
    )

    readonly property var bodyLarge: _makeStyle(
        DaixToken.sp(16), DaixToken.dp(24), Font.Normal, DaixToken.sp(0.5), Font.Medium, DaixToken.sp(0.15)
    )
    readonly property var bodyMedium: _makeStyle(
        DaixToken.sp(14), DaixToken.dp(20), Font.Normal, DaixToken.sp(0.25), Font.Medium, DaixToken.sp(0.1)
    )
    readonly property var bodySmall: _makeStyle(
        DaixToken.sp(12), DaixToken.dp(16), Font.Normal, DaixToken.sp(0.4), Font.Medium, DaixToken.sp(0.15)
    )

    readonly property var labelLarge: _makeStyle(
        DaixToken.sp(14), DaixToken.dp(20), Font.Medium, DaixToken.sp(0.1), Font.DemiBold, DaixToken.sp(0.05)
    )
    readonly property var labelMedium: _makeStyle(
        DaixToken.sp(12), DaixToken.dp(16), Font.Medium, DaixToken.sp(0.5), Font.DemiBold, DaixToken.sp(0.2)
    )
    readonly property var labelSmall: _makeStyle(
        DaixToken.sp(11), DaixToken.dp(16), Font.Medium, DaixToken.sp(0.5), Font.DemiBold, DaixToken.sp(0.2)
    )

    // --- 15 Emphasized стилей (итого 30 стилей шкалы M3E) ---
    readonly property var displayLargeEmphasized: _makeEmphasizedStyle(displayLarge)
    readonly property var displayMediumEmphasized: _makeEmphasizedStyle(displayMedium)
    readonly property var displaySmallEmphasized: _makeEmphasizedStyle(displaySmall)

    readonly property var headlineLargeEmphasized: _makeEmphasizedStyle(headlineLarge)
    readonly property var headlineMediumEmphasized: _makeEmphasizedStyle(headlineMedium)
    readonly property var headlineSmallEmphasized: _makeEmphasizedStyle(headlineSmall)

    readonly property var titleLargeEmphasized: _makeEmphasizedStyle(titleLarge)
    readonly property var titleMediumEmphasized: _makeEmphasizedStyle(titleMedium)
    readonly property var titleSmallEmphasized: _makeEmphasizedStyle(titleSmall)

    readonly property var bodyLargeEmphasized: _makeEmphasizedStyle(bodyLarge)
    readonly property var bodyMediumEmphasized: _makeEmphasizedStyle(bodyMedium)
    readonly property var bodySmallEmphasized: _makeEmphasizedStyle(bodySmall)

    readonly property var labelLargeEmphasized: _makeEmphasizedStyle(labelLarge)
    readonly property var labelMediumEmphasized: _makeEmphasizedStyle(labelMedium)
    readonly property var labelSmallEmphasized: _makeEmphasizedStyle(labelSmall)
}
