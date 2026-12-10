import SwiftUI

// Hand-drawn shapes. A fixed seed per item keeps each line's wobble stable between redraws.

struct SeededRandom: RandomNumberGenerator {
    private var state: UInt64
    init(seed: UInt64) { state = seed &+ 0x9E37_79B9_7F4A_7C15 }

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58_476D_1CE4_E5B9
        z = (z ^ (z >> 27)) &* 0x94D0_49BB_1331_11EB
        return z ^ (z >> 31)
    }

    /// Uniform value in -amount...amount.
    mutating func jitter(_ amount: CGFloat) -> CGFloat {
        let unit = CGFloat(next() >> 11) / CGFloat(UInt64(1) << 53)
        return (unit * 2 - 1) * amount
    }
}

extension String {
    /// FNV-1a hash, stable across launches (unlike `hashValue`).
    var stableSeed: UInt64 {
        var hash: UInt64 = 0xCBF2_9CE4_8422_2325
        for byte in utf8 {
            hash ^= UInt64(byte)
            hash = hash &* 0x0000_0100_0000_01B3
        }
        return hash
    }
}

/// A slightly wavy pencil line across the middle of its rect.
struct SketchLine: Shape {
    var seed: UInt64
    var wobble: CGFloat = 1.1
    /// Positive values make the line rise toward the end, like a quick strike-through.
    var slant: CGFloat = 0
    var segments: Int = 5

    func path(in rect: CGRect) -> Path {
        var rng = SeededRandom(seed: seed)
        var path = Path()
        let step = rect.width / CGFloat(segments)
        func y(at x: CGFloat) -> CGFloat {
            let t = rect.width > 0 ? (x - rect.minX) / rect.width : 0
            return rect.midY + slant * (0.5 - t)
        }
        var previous = CGPoint(x: rect.minX + rng.jitter(1.5), y: y(at: rect.minX) + rng.jitter(wobble))
        path.move(to: previous)
        for i in 1...segments {
            let x = rect.minX + step * CGFloat(i) + (i == segments ? rng.jitter(1.5) : 0)
            let point = CGPoint(x: x, y: y(at: x) + rng.jitter(wobble))
            let control = CGPoint(x: (previous.x + point.x) / 2, y: y(at: x) + rng.jitter(wobble * 1.6))
            path.addQuadCurve(to: point, control: control)
            previous = point
        }
        return path
    }
}

/// A wobbly square that does not quite close, like a box drawn in one go.
struct SketchBox: Shape {
    var seed: UInt64

    func path(in rect: CGRect) -> Path {
        var rng = SeededRandom(seed: seed &+ 11)
        let r = rect.insetBy(dx: 1.5, dy: 1.5)
        let j: CGFloat = 1.0
        let corners = [
            CGPoint(x: r.minX, y: r.minY), CGPoint(x: r.maxX, y: r.minY),
            CGPoint(x: r.maxX, y: r.maxY), CGPoint(x: r.minX, y: r.maxY)
        ].map { CGPoint(x: $0.x + rng.jitter(j), y: $0.y + rng.jitter(j)) }

        var path = Path()
        path.move(to: corners[0])
        for i in 0..<4 {
            let a = corners[i]
            let b = corners[(i + 1) % 4]
            let control = CGPoint(x: (a.x + b.x) / 2 + rng.jitter(j), y: (a.y + b.y) / 2 + rng.jitter(j))
            // The last side overshoots a little past the starting corner.
            let end = i == 3 ? CGPoint(x: b.x + 2 + rng.jitter(0.8), y: b.y - 0.5 + rng.jitter(0.8)) : b
            path.addQuadCurve(to: end, control: control)
        }
        return path
    }
}

/// A quick tick mark.
struct SketchCheck: Shape {
    var seed: UInt64

    func path(in rect: CGRect) -> Path {
        var rng = SeededRandom(seed: seed &+ 23)
        var path = Path()
        let start = CGPoint(x: rect.minX + rect.width * 0.18 + rng.jitter(0.8), y: rect.minY + rect.height * 0.52)
        let bottom = CGPoint(x: rect.minX + rect.width * 0.42, y: rect.minY + rect.height * 0.80 + rng.jitter(0.8))
        let end = CGPoint(x: rect.minX + rect.width * 0.95 + rng.jitter(1), y: rect.minY - rect.height * 0.05)
        path.move(to: start)
        path.addLine(to: bottom)
        path.addQuadCurve(to: end, control: CGPoint(x: bottom.x + rect.width * 0.2, y: bottom.y - rect.height * 0.45))
        return path
    }
}

/// Strokes a shape twice with a small offset so it reads as graphite, not vector.
struct PencilStroke<S: Shape>: View {
    var shape: S
    var color: Color
    var width: CGFloat = 1.6

    var body: some View {
        ZStack {
            shape.stroke(color.opacity(0.88), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            shape.stroke(color.opacity(0.3), style: StrokeStyle(lineWidth: width * 0.55, lineCap: .round, lineJoin: .round))
                .offset(x: 0.6, y: 0.5)
        }
    }
}

struct SketchDivider: View {
    var seed: UInt64
    @Environment(\.ink) private var ink

    var body: some View {
        PencilStroke(shape: SketchLine(seed: seed, wobble: 0.9, segments: 8), color: ink.color.opacity(0.45), width: 1.1)
            .frame(height: 6)
    }
}
