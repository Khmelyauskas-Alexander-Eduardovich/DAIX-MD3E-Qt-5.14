pragma Singleton
import QtQuick 2.12

QtObject {
    id: motion

    property bool reduceMotion: false

    // M3E Spatial schemes: быстрый старт, упругий доворот (overshoot) и затухание
    readonly property var spatialFast: ({
        duration: 160,
        durationMs: 160,
        easingType: Easing.OutCubic,
        bezierCurve: [0.20, 0.00, 0.00, 1.00],
        stiffness: 380.0,
        dampingRatio: 0.72,
        spring: 0.0800,
        damping: 0.3394,
        overshoot: 0.28
    })

    readonly property var spatialDefault: ({
        duration: 240,
        durationMs: 240,
        easingType: Easing.OutCubic,
        bezierCurve: [0.20, 0.00, 0.00, 1.00],
        stiffness: 240.0,
        dampingRatio: 0.76,
        spring: 0.0520,
        damping: 0.3800,
        overshoot: 0.34
    })

    readonly property var spatialSlow: ({
        duration: 340,
        durationMs: 340,
        easingType: Easing.OutCubic,
        bezierCurve: [0.20, 0.00, 0.00, 1.00],
        stiffness: 160.0,
        dampingRatio: 0.80,
        spring: 0.0320,
        damping: 0.4200,
        overshoot: 0.40
    })

    // M3E Effects schemes: чистые переходы состояний (state layer / alpha / color)
    readonly property var effectsFast: ({
        duration: 80,
        durationMs: 80,
        easingType: Easing.OutCubic,
        bezierCurve: [0.20, 0.00, 0.00, 1.00]
    })

    readonly property var effectsDefault: ({
        duration: 150,
        durationMs: 150,
        easingType: Easing.OutCubic,
        bezierCurve: [0.20, 0.00, 0.00, 1.00]
    })

    readonly property var effectsSlow: ({
        duration: 240,
        durationMs: 240,
        easingType: Easing.OutCubic,
        bezierCurve: [0.20, 0.00, 0.00, 1.00]
    })

    readonly property QtObject active: QtObject {
        readonly property var spatialFast: motion.spatialFast
        readonly property var spatialDefault: motion.spatialDefault
        readonly property var spatialSlow: motion.spatialSlow
        readonly property var effectsFast: motion.effectsFast
        readonly property var effectsDefault: motion.effectsDefault
        readonly property var effectsSlow: motion.effectsSlow
    }

    function duration(spec) {
        if (reduceMotion) return 0
        if (!spec) return 150
        if (spec.duration !== undefined) return spec.duration
        if (spec.durationMs !== undefined) return spec.durationMs
        return 150
    }

    function easingType(spec) {
        if (!spec || spec.easingType === undefined) return Easing.OutCubic
        return spec.easingType
    }

    function bezierCurve(spec) {
        if (!spec || !spec.bezierCurve) return []
        return spec.bezierCurve
    }

    function effectsDuration(spec) {
        return duration(spec)
    }

    // Затухающая пружина M3E: 0 -> 1 с упругим проскоком и затуханием к 1.0
    function springProgress(t, spec) {
        var x = Number(t)
        if (isNaN(x)) return 1.0
        if (reduceMotion) return x <= 0.0 ? 0.0 : 1.0
        if (x <= 0.0) return 0.0
        if (x >= 1.0) return 1.0

        var zeta = (spec && spec.dampingRatio !== undefined) ? Number(spec.dampingRatio) : 0.76
        zeta = Math.max(0.35, Math.min(0.98, zeta))
        var over = (spec && spec.overshoot !== undefined) ? Number(spec.overshoot) : 0.34
        over = Math.max(0.0, Math.min(0.65, over))

        // Упругий импульс с экспоненциальным затуханием и выходом ровно в 1.0 при x = 1.0
        var decay = Math.exp(-zeta * 5.2 * x)
        var wave = Math.sin(x * Math.PI * 1.35)
        var outCubic = 1.0 - Math.pow(1.0 - x, 3.0)
        return outCubic + over * decay * wave
    }
}
