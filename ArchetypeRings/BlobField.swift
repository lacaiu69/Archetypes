import SwiftUI

struct ColorCloudField: View {
    let rings: Rings
    var intensity: CGFloat = 1.0
    var speed: CGFloat = 1.0
    var movementScale: CGFloat = 1.0

    var body: some View {
        TimelineView(.animation) { context in
            let t = CGFloat(context.date.timeIntervalSinceReferenceDate) * speed
            let w = rings.weights
            let blobCount = 26

            Canvas { ctx, size in
                let minSide = min(size.width, size.height)

                for i in 0..<blobCount {
                    let fi = CGFloat(i)
                    let phase = t * (0.20 + 0.010 * fi) + fi * 1.9

                    let move = 0.20 * movementScale
                    let x = size.width  * (0.5 + move * sin(phase))
                    let y = size.height * (0.5 + move * cos(phase * 0.92))

                    let r = minSide * (0.11 + 0.05 * sin(phase * 0.65 + fi))

                    // Per-blob recipe jitters (but anchored to ring weights)
                    let jitterA = 0.10 * sin(phase + 0.7*fi)
                    let jitterB = 0.10 * cos(phase*0.9 + 1.1*fi)
                    let jitterC = 0.10 * sin(phase*1.1 + 0.4*fi)
                    let jitterD = 0.10 * cos(phase*0.8 + 0.9*fi)

                    var a = max(0.0, w.vms + jitterA)
                    var b = max(0.0, w.som + jitterB)
                    var c = max(0.0, w.psy + jitterC)
                    var d = max(0.0, w.uro + jitterD)
                    let s = max(0.0001, a+b+c+d)
                    a /= s; b /= s; c /= s; d /= s

                    let rect = CGRect(x: x - r, y: y - r, width: r*2, height: r*2)
                    let path = Path(ellipseIn: rect)

                    // ✅ Stronger but still soft
                    let base = 0.085 * intensity
                    let wobble = 0.75 + 0.25 * sin(phase * 0.8)
                    let k = base * wobble

                    ctx.fill(path, with: .color(RingTint.vms.opacity(k * a)))
                    ctx.fill(path, with: .color(RingTint.som.opacity(k * b)))
                    ctx.fill(path, with: .color(RingTint.psy.opacity(k * c)))
                    ctx.fill(path, with: .color(RingTint.uro.opacity(k * d)))
                }
            }
        }
    }
}
