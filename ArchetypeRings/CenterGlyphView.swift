import SwiftUI

struct CenterGlyphView: View {
    let phenotype: Phenotype
    private let innerCircleSize: CGFloat = 140 * 0.85

    var body: some View {
        TimelineView(.animation) { context in
            let t = context.date.timeIntervalSinceReferenceDate

            let breathe = 1.0 + 0.018 * sin(t * 0.85)
            let rotate  = 1.2 * sin(t * 0.35)
            let driftX  = 1.5 * sin(t * 0.45)
            let driftY  = 1.2 * cos(t * 0.40)

            ZStack {
                ColorCloudField(rings: phenotype.rings, intensity: 1.0, speed: 0.9, movementScale: 0.95)
                    .clipShape(Circle())
                    .frame(width: innerCircleSize, height: innerCircleSize)
                    .blur(radius: 18)
                    .opacity(0.78)

                glyph
                    .frame(width: innerCircleSize, height: innerCircleSize)
                    .scaleEffect(0.85 * breathe)
                    .rotationEffect(.degrees(rotate))
                    .offset(x: driftX, y: driftY)
                    .blur(radius: 7)
                    .opacity(0.70)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var glyph: some View {
        let ink = phenotype.rings.mixedColor

        switch phenotype {
        case .cognitiveMoodDominant:
            SwirlGlyph().stroke(ink, lineWidth: 10)
        case .classicTransition:
            OrbitGlyph().stroke(ink, lineWidth: 10)
        case .vasomotorOnly:
            PulseGlyph().stroke(ink, lineWidth: 12)
        case .multiSystem:
            CellularGlyph().stroke(ink, lineWidth: 10)
        case .somaticDominant:
            WavesGlyph().stroke(ink, lineWidth: 10)
        case .urogenitalDominant:
            DropletGlyph().stroke(ink, lineWidth: 10)
        case .minimalSymptoms:
            DotGlyph().fill(ink)
        }
    }
}
