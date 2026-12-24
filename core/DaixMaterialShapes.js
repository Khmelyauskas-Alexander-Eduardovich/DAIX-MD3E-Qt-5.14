.pragma library

var POINT_COUNT = 120;

var SHAPE_NAMES = [
    "Circle", "Square", "Slanted", "Arch", "SemiCircle",
    "Oval", "Pill", "Triangle", "Diamond", "Pentagon",
    "Gem", "PixelCircle", "PixelTriangle", "Sunny", "VerySunny",
    "Burst", "SoftBurst", "Cookie4Sided", "Cookie6Sided", "Cookie7Sided",
    "Cookie9Sided", "Cookie12Sided", "Clover4Leaf", "Clover8Leaf", "Flower",
    "Puffy", "PuffyDiamond", "Boom", "SoftBoom", "Ghostish",
    "Bun", "ClamShell", "Heart", "Octagon", "Scallop"
];

function _clamp01(v) {
    return v < 0.0 ? 0.0 : (v > 1.0 ? 1.0 : v);
}

// Выравнивает замкнутый контур так, чтобы i=0 всегда начинался строго на 0 рад (справа на 3 часах)
function _alignStartAtZeroAngle(pts) {
    var n = pts.length;
    if (n === 0) return pts;
    var bestIdx = 0;
    var bestScore = -1e9;
    for (var i = 0; i < n; i++) {
        var dx = pts[i][0] - 0.5;
        var dy = pts[i][1] - 0.5;
        var ang = Math.atan2(dy, dx); // в радианах [-PI, PI], 0 = строго вправо
        var dist = Math.sqrt(dx * dx + dy * dy);
        var score = -Math.abs(ang) * 10.0 + dist;
        if (score > bestScore) {
            bestScore = score;
            bestIdx = i;
        }
    }
    if (bestIdx === 0) return pts;
    var aligned = new Array(n);
    for (var k = 0; k < n; k++) {
        aligned[k] = pts[(bestIdx + k) % n];
    }
    return aligned;
}

function _sampleClosedPolyline(pts, count) {
    var n = pts.length;
    if (n === 0) return [];
    var segLens = new Array(n);
    var total = 0.0;
    var i, a, b, dx, dy, len;

    for (i = 0; i < n; i++) {
        a = pts[i];
        b = pts[(i + 1) % n];
        dx = b[0] - a[0];
        dy = b[1] - a[1];
        len = Math.sqrt(dx * dx + dy * dy);
        segLens[i] = len;
        total += len;
    }

    if (total <= 1e-9) {
        var flat = new Array(count);
        for (i = 0; i < count; i++) flat[i] = [pts[0][0], pts[0][1]];
        return flat;
    }

    var out = new Array(count);
    var k, target, acc, nextAcc, t, placed;
    for (k = 0; k < count; k++) {
        target = (k / count) * total;
        acc = 0.0;
        placed = false;
        for (i = 0; i < n; i++) {
            nextAcc = acc + segLens[i];
            if (target <= nextAcc || i === n - 1) {
                t = segLens[i] > 1e-9 ? (target - acc) / segLens[i] : 0.0;
                a = pts[i];
                b = pts[(i + 1) % n];
                out[k] = [
                    _clamp01(a[0] + (b[0] - a[0]) * t),
                    _clamp01(a[1] + (b[1] - a[1]) * t)
                ];
                placed = true;
                break;
            }
            acc = nextAcc;
        }
        if (!placed) {
            out[k] = [_clamp01(pts[n - 1][0]), _clamp01(pts[n - 1][1])];
        }
    }
    return _alignStartAtZeroAngle(out);
}

function _polarSamples(radiusFn, rotDeg) {
    var rot = ((rotDeg || 0) * Math.PI) / 180.0;
    var pts = new Array(POINT_COUNT);
    var i, th, r, a;
    for (i = 0; i < POINT_COUNT; i++) {
        th = (2.0 * Math.PI * i) / POINT_COUNT;
        r = radiusFn(th);
        if (r < 0.02) r = 0.02;
        if (r > 0.495) r = 0.495;
        a = th + rot;
        pts[i] = [
            _clamp01(0.5 + r * Math.cos(a)),
            _clamp01(0.5 + r * Math.sin(a))
        ];
    }
    return _alignStartAtZeroAngle(pts);
}

function _roundedPolygon(vertices, rCorner, stepsPerCorner) {
    var n = vertices.length;
    var steps = stepsPerCorner || 6;
    var raw = [];
    var i, prev, curr, next, v1x, v1y, v2x, v2y, len1, len2, cut, p1, p2, s, t, u, x, y;

    for (i = 0; i < n; i++) {
        prev = vertices[(i - 1 + n) % n];
        curr = vertices[i];
        next = vertices[(i + 1) % n];

        v1x = prev[0] - curr[0];
        v1y = prev[1] - curr[1];
        v2x = next[0] - curr[0];
        v2y = next[1] - curr[1];

        len1 = Math.sqrt(v1x * v1x + v1y * v1y) || 1.0;
        len2 = Math.sqrt(v2x * v2x + v2y * v2y) || 1.0;
        cut = Math.min(rCorner, len1 * 0.42, len2 * 0.42);

        p1 = [curr[0] + (v1x / len1) * cut, curr[1] + (v1y / len1) * cut];
        p2 = [curr[0] + (v2x / len2) * cut, curr[1] + (v2y / len2) * cut];

        for (s = 0; s <= steps; s++) {
            t = s / steps;
            u = 1.0 - t;
            x = u * u * p1[0] + 2.0 * u * t * curr[0] + t * t * p2[0];
            y = u * u * p1[1] + 2.0 * u * t * curr[1] + t * t * p2[1];
            raw.push([x, y]);
        }
    }
    return _sampleClosedPolyline(raw, POINT_COUNT);
}

function _grid8Shape(maskRows) {
    var cell = 0.92 / 8.0;
    var ox = 0.04;
    var oy = 0.04;
    var centers = [];
    var r, c, x0, y0, cx, cy, sumX, sumY, i;

    for (r = 0; r < 8; r++) {
        for (c = 0; c < 8; c++) {
            if (maskRows[r][c] === 1) {
                x0 = ox + c * cell;
                y0 = oy + r * cell;
                centers.push([x0 + cell * 0.5, y0 + cell * 0.5]);
            }
        }
    }

    sumX = 0.0;
    sumY = 0.0;
    for (i = 0; i < centers.length; i++) {
        sumX += centers[i][0];
        sumY += centers[i][1];
    }
    cx = centers.length > 0 ? sumX / centers.length : 0.5;
    cy = centers.length > 0 ? sumY / centers.length : 0.5;

    var ring = [];
    var buckets = 24;
    var b, ang, bestDist, bestPt, d;
    for (b = 0; b < buckets; b++) {
        ang = -Math.PI + (2.0 * Math.PI * (b + 0.5)) / buckets;
        bestDist = -1.0;
        bestPt = [0.5, 0.5];
        for (i = 0; i < centers.length; i++) {
            var dx = centers[i][0] - cx;
            var dy = centers[i][1] - cy;
            var pAng = Math.atan2(dy, dx);
            var diff = Math.abs(Math.atan2(Math.sin(pAng - ang), Math.cos(pAng - ang)));
            if (diff < (Math.PI / buckets) * 1.45) {
                d = Math.sqrt(dx * dx + dy * dy);
                if (d > bestDist) {
                    bestDist = d;
                    bestPt = [
                        centers[i][0] + Math.cos(ang) * cell * 0.45,
                        centers[i][1] + Math.sin(ang) * cell * 0.45
                    ];
                }
            }
        }
        ring.push(bestPt);
    }

    return _sampleClosedPolyline(ring, POINT_COUNT);
}

function _heartParametric() {
    var pts = new Array(POINT_COUNT);
    var i, t, sinT, x, yRaw, y;
    for (i = 0; i < POINT_COUNT; i++) {
        t = (2.0 * Math.PI * i) / POINT_COUNT;
        sinT = Math.sin(t);
        x = 0.5 + 0.44 * sinT * sinT * sinT;
        yRaw = 0.37 * Math.cos(t)
             - 0.14 * Math.cos(2.0 * t)
             - 0.05 * Math.cos(3.0 * t)
             - 0.02 * Math.cos(4.0 * t);
        y = 0.48 - yRaw;
        pts[i] = [_clamp01(x), _clamp01(y)];
    }
    return _alignStartAtZeroAngle(pts);
}

function _boomShape() {
    var lobes = 15;
    var pts = new Array(POINT_COUNT);
    var i, th, sector, u, rOut, rIn, env, r;
    for (i = 0; i < POINT_COUNT; i++) {
        th = (2.0 * Math.PI * i) / POINT_COUNT;
        sector = Math.floor((th / (2.0 * Math.PI)) * lobes);
        u = ((th / (2.0 * Math.PI)) * lobes) - sector;
        rOut = 0.46 + 0.035 * Math.sin(2.3 * sector);
        rIn = 0.25 + 0.030 * Math.cos(1.7 * sector);
        env = Math.pow(Math.sin(Math.PI * u), 0.7);
        r = rIn + (rOut - rIn) * env;
        pts[i] = [
            _clamp01(0.5 + r * Math.cos(th)),
            _clamp01(0.5 + r * Math.sin(th))
        ];
    }
    return _alignStartAtZeroAngle(pts);
}

function _ghostishShape() {
    var pts = [];
    var i, th, t;
    for (i = 0; i < 45; i++) {
        th = Math.PI + (Math.PI * i) / 44.0;
        pts.push([0.5 + 0.42 * Math.cos(th), 0.46 + 0.42 * Math.sin(th)]);
    }
    for (i = 0; i < 15; i++) {
        t = i / 14.0;
        pts.push([0.92, 0.46 + t * 0.40]);
    }
    for (i = 0; i < 30; i++) {
        t = i / 29.0;
        pts.push([0.92 - t * 0.84, 0.86 + 0.055 * Math.sin(3.0 * Math.PI * (1.0 - t))]);
    }
    for (i = 0; i < 30; i++) {
        t = i / 29.0;
        pts.push([0.08, 0.86 - t * 0.40]);
    }
    return _sampleClosedPolyline(pts, POINT_COUNT);
}

function _bunShape() {
    var pts = new Array(POINT_COUNT);
    var i, t, sinT, pinch, x, y;
    for (i = 0; i < POINT_COUNT; i++) {
        t = (2.0 * Math.PI * i) / POINT_COUNT;
        sinT = Math.sin(t);
        pinch = 1.0 - 0.22 * Math.exp(-18.0 * sinT * sinT);
        x = 0.5 + 0.46 * pinch * Math.cos(t);
        y = 0.5 + 0.42 * sinT;
        pts[i] = [_clamp01(x), _clamp01(y)];
    }
    return _alignStartAtZeroAngle(pts);
}

function _clamShellShape() {
    var pts = [];
    var i, a;
    for (i = 0; i < 60; i++) {
        a = (-5.0 * Math.PI) / 6.0 + ((4.0 * Math.PI) / 6.0) * (i / 59.0);
        pts.push([0.5 + 0.47 * Math.cos(a), 0.52 + 0.47 * Math.sin(a)]);
    }
    pts.push([0.68, 0.88], [0.32, 0.88]);
    return _sampleClosedPolyline(pts, POINT_COUNT);
}

var _CACHE = {};

function shapePoints(name) {
    if (_CACHE[name]) return _CACHE[name];

    var pts;
    if (name === "Circle") {
        pts = _polarSamples(function () { return 0.48; }, 0);
    } else if (name === "Square") {
        pts = _roundedPolygon([[0.07, 0.07], [0.93, 0.07], [0.93, 0.93], [0.07, 0.93]], 0.15, 6);
    } else if (name === "Slanted") {
        pts = _roundedPolygon([[0.18, 0.08], [0.94, 0.08], [0.82, 0.92], [0.06, 0.92]], 0.12, 6);
    } else if (name === "Arch") {
        pts = _roundedPolygon([
            [0.06, 0.94], [0.06, 0.45], [0.25, 0.14],
            [0.50, 0.06], [0.75, 0.14], [0.94, 0.45], [0.94, 0.94]
        ], 0.09, 5);
    } else if (name === "SemiCircle") {
        pts = _roundedPolygon([
            [0.04, 0.72], [0.12, 0.42], [0.32, 0.26],
            [0.50, 0.22], [0.68, 0.26], [0.88, 0.42], [0.96, 0.72]
        ], 0.08, 5);
    } else if (name === "Oval") {
        pts = _polarSamples(function (th) {
            var a = 0.49, b = 0.34;
            var c = Math.cos(th), s = Math.sin(th);
            return (a * b) / Math.sqrt(b * b * c * c + a * a * s * s);
        }, -45);
        } else if (name === "Pill") {
        pts = _roundedPolygon([[0.06, 0.28], [0.94, 0.28], [0.94, 0.72], [0.06, 0.72]], 0.22, 7);
        } else if (name === "Triangle") {
        pts = _roundedPolygon([[0.50, 0.05], [0.93, 0.88], [0.07, 0.88]], 0.14, 7);
        } else if (name === "Diamond") {
        pts = _roundedPolygon([[0.50, 0.03], [0.92, 0.50], [0.50, 0.97], [0.08, 0.50]], 0.12, 7);
        } else if (name === "Pentagon") {
        var pent = [];
        for (var p = 0; p < 5; p++) {
        var pa = -Math.PI * 0.5 + (2.0 * Math.PI * p) / 5.0;
        pent.push([0.5 + 0.48 * Math.cos(pa), 0.5 + 0.48 * Math.sin(pa)]);
        }
        pts = _roundedPolygon(pent, 0.11, 6);
        } else if (name === "Gem") {
        pts = _roundedPolygon([[0.27, 0.06], [0.73, 0.06], [0.96, 0.45], [0.50, 0.95], [0.04, 0.45]], 0.09, 6);
        } else if (name === "PixelCircle") {
        pts = _grid8Shape([,
        ,
        ,
        ,
        ,
        ,
        ,
        [0, 0, 1, 1, 1, 1, 0, 0]
        ]);
        } else if (name === "PixelTriangle") {
        pts = _grid8Shape([,
        ,
        ,
        ,
        ,
        ,
        ,
        [1, 1, 1, 1, 1, 1, 1, 1]
        ]);
        } else if (name === "Sunny") {
        pts = _polarSamples(function (th) { return 0.44 + 0.06 * Math.cos(8.0 * th); }, 0);
        } else if (name === "VerySunny") {
        pts = _polarSamples(function (th) { return 0.455 + 0.045 * Math.cos(12.0 * th); }, 0);
        } else if (name === "Burst") {
        pts = _polarSamples(function (th) { return 0.40 + 0.10 * Math.cos(12.0 * th); }, 0);
        } else if (name === "SoftBurst") {
        pts = _polarSamples(function (th) { return 0.42 + 0.08 * Math.cos(10.0 * th); }, 0);
        } else if (name === "Cookie4Sided") {
        pts = _polarSamples(function (th) { return 0.435 + 0.065 * Math.cos(4.0 * th); }, 0);
        } else if (name === "Cookie6Sided") {
        pts = _polarSamples(function (th) { return 0.435 + 0.065 * Math.cos(6.0 * th); }, 0);
        } else if (name === "Cookie7Sided") {
        pts = _polarSamples(function (th) { return 0.435 + 0.065 * Math.cos(7.0 * th); }, 0);
        } else if (name === "Cookie9Sided") {
        pts = _polarSamples(function (th) { return 0.435 + 0.065 * Math.cos(9.0 * th); }, 0);
        } else if (name === "Cookie12Sided") {
        pts = _polarSamples(function (th) { return 0.435 + 0.065 * Math.cos(12.0 * th); }, 0);
        } else if (name === "Clover4Leaf") {
        pts = _polarSamples(function (th) {
        return 0.24 + 0.25 * Math.pow(Math.abs(Math.cos(2.0 * th)), 0.65);
        }, 0);
        } else if (name === "Clover8Leaf") {
        pts = _polarSamples(function (th) {
        return 0.24 + 0.25 * Math.pow(Math.abs(Math.cos(4.0 * th)), 0.65);
        }, 0);
        } else if (name === "Flower") {
        pts = _polarSamples(function (th) {
        return 0.34 + 0.14 * Math.cos(8.0 * th) + 0.03 * Math.cos(16.0 * th);
        }, 0);
        } else if (name === "Puffy") {
        pts = _polarSamples(function (th) {
        return 0.42 + 0.075 * Math.abs(Math.sin(6.0 * th));
        }, 0);
        } else if (name === "PuffyDiamond") {
        pts = _polarSamples(function (th) {
        return 0.36 + 0.13 * Math.abs(Math.cos(2.0 * th));
        }, 0);
        } else if (name === "Boom") {
        pts = _boomShape();
        } else if (name === "SoftBoom") {
        pts = _polarSamples(function (th) { return 0.425 + 0.075 * Math.cos(16.0 * th); }, 0);
        } else if (name === "Ghostish") {
        pts = _ghostishShape();
        } else if (name === "Bun") {
        pts = _bunShape();
        } else if (name === "ClamShell") {
        pts = _clamShellShape();
        } else if (name === "Heart") {
        pts = _heartParametric();
        } else if (name === "Octagon") {
        var oct = [];
        for (var o = 0; o < 8; o++) {
        var oa = Math.PI * 0.125 + (2.0 * Math.PI * o) / 8.0;
        oct.push([0.5 + 0.48 * Math.cos(oa), 0.5 + 0.48 * Math.sin(oa)]);
        }
        pts = _roundedPolygon(oct, 0.08, 5);
        } else if (name === "Scallop") {
        pts = _polarSamples(function (th) { return 0.45 + 0.04 * Math.sin(16.0 * th); }, 0);
        } else {
        pts = _polarSamples(function () { return 0.48; }, 0);
        }
        _CACHE[name] = pts;
        return pts;
        }
        // Поддерживает пружинный overshoot (t чуть > 1.0 или < 0.0) для M3 Expressive!
        function morphPoints(fromName, toName, progress) {
        var a = shapePoints(fromName);
        var b = shapePoints(toName);
        var t = Math.max(-0.15, Math.min(1.15, progress));
        if (Math.abs(t) < 1e-6) return a;
        if (Math.abs(t - 1.0) < 1e-6) return b;
        var out = new Array(POINT_COUNT);
        var i, pA, pB;
        for (i = 0; i < POINT_COUNT; i++) {
        pA = a[i];
        pB = b[i];
        out[i] = [
        _clamp01(pA[0] + (pB[0] - pA[0]) * t),
        _clamp01(pA[1] + (pB[1] - pA[1]) * t)
        ];
        }
        return out;
        }
