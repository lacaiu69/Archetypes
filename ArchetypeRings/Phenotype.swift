import Foundation
import SwiftUI


import SwiftUI

import SwiftUI

extension Rings {

    /// Normalized weights that sum to 1 (safe)
    var weights: (vms: CGFloat, som: CGFloat, psy: CGFloat, uro: CGFloat) {
        let a = CGFloat(max(0, vms))
        let b = CGFloat(max(0, somatic))
        let c = CGFloat(max(0, psych))
        let d = CGFloat(max(0, urogenital))
        let s = max(0.0001, a + b + c + d)
        return (a/s, b/s, c/s, d/s)
    }

    /// Single tint representing the 4-ring mixture (real RGB blend)
    var mixedColor: Color {
        let w = weights

        let v = RingTint.vmsRGB
        let s = RingTint.somRGB
        let p = RingTint.psyRGB
        let u = RingTint.uroRGB

        let r = v.r*w.vms + s.r*w.som + p.r*w.psy + u.r*w.uro
        let g = v.g*w.vms + s.g*w.som + p.g*w.psy + u.g*w.uro
        let b = v.b*w.vms + s.b*w.som + p.b*w.psy + u.b*w.uro

        // lift toward white = more premium/pastel
        let lift: CGFloat = 0.12
        return Color(
            red: Double(r + (1 - r) * lift),
            green: Double(g + (1 - g) * lift),
            blue: Double(b + (1 - b) * lift)
        )
        .opacity(0.80)
    }
}



extension Phenotype {

    struct CenterMotion {
        // blob layer
        var blobIntensity: CGFloat
        var blobSpeed: CGFloat
        var blobMovementScale: CGFloat
        var blobBlur: CGFloat
        var blobOpacity: CGFloat

        // glyph layer
        var glyphScale: CGFloat
        var glyphBlur: CGFloat
        var glyphOpacity: CGFloat
        var inkColor: Color

        // motion
        var breatheAmp: CGFloat
        var breatheSpeed: CGFloat
        var rotateAmp: CGFloat
        var rotateSpeed: CGFloat
        var driftAmp: CGFloat
        var driftSpeed: CGFloat
    }

    var centerMotion: CenterMotion {
        // shared “ink” (slightly darker than light UI)
        let ink = Color(red: 0.72, green: 0.73, blue: 0.79)

        switch self {

        case .cognitiveMoodDominant:
            // more “neural”: slightly lively, not too much
            return .init(
                blobIntensity: 0.70, blobSpeed: 0.95, blobMovementScale: 0.95, blobBlur: 18, blobOpacity: 0.55,
                glyphScale: 0.85, glyphBlur: 8, glyphOpacity: 0.80, inkColor: ink,
                breatheAmp: 0.020, breatheSpeed: 0.95,
                rotateAmp: 1.6, rotateSpeed: 0.42,
                driftAmp: 1.8, driftSpeed: 0.55
            )

        case .classicTransition:
            // balanced + steady
            return .init(
                blobIntensity: 0.65, blobSpeed: 0.80, blobMovementScale: 0.85, blobBlur: 18, blobOpacity: 0.50,
                glyphScale: 0.85, glyphBlur: 8, glyphOpacity: 0.78, inkColor: ink,
                breatheAmp: 0.016, breatheSpeed: 0.78,
                rotateAmp: 1.0, rotateSpeed: 0.30,
                driftAmp: 1.2, driftSpeed: 0.42
            )

        case .vasomotorOnly:
            // tight + faster micro pulse, less drift
            return .init(
                blobIntensity: 0.55, blobSpeed: 1.15, blobMovementScale: 0.70, blobBlur: 17, blobOpacity: 0.48,
                glyphScale: 0.86, glyphBlur: 7, glyphOpacity: 0.82, inkColor: ink,
                breatheAmp: 0.022, breatheSpeed: 1.10,
                rotateAmp: 0.6, rotateSpeed: 0.55,
                driftAmp: 0.8, driftSpeed: 0.75
            )

        case .multiSystem:
            // most active: richer blobs + more drift
            return .init(
                blobIntensity: 1.00, blobSpeed: 1.05, blobMovementScale: 1.05, blobBlur: 19, blobOpacity: 0.62,
                glyphScale: 0.86, glyphBlur: 9, glyphOpacity: 0.86, inkColor: ink,
                breatheAmp: 0.024, breatheSpeed: 1.00,
                rotateAmp: 2.0, rotateSpeed: 0.50,
                driftAmp: 2.4, driftSpeed: 0.62
            )

        case .somaticDominant:
            // grounded: slower, heavier blur
            return .init(
                blobIntensity: 0.75, blobSpeed: 0.70, blobMovementScale: 0.80, blobBlur: 20, blobOpacity: 0.56,
                glyphScale: 0.85, glyphBlur: 9, glyphOpacity: 0.80, inkColor: ink,
                breatheAmp: 0.014, breatheSpeed: 0.62,
                rotateAmp: 0.8, rotateSpeed: 0.22,
                driftAmp: 1.0, driftSpeed: 0.35
            )

        case .urogenitalDominant:
            // diffuse + quiet
            return .init(
                blobIntensity: 0.60, blobSpeed: 0.62, blobMovementScale: 0.75, blobBlur: 21, blobOpacity: 0.52,
                glyphScale: 0.85, glyphBlur: 10, glyphOpacity: 0.76, inkColor: ink,
                breatheAmp: 0.012, breatheSpeed: 0.55,
                rotateAmp: 0.7, rotateSpeed: 0.18,
                driftAmp: 0.9, driftSpeed: 0.28
            )

        case .minimalSymptoms:
            // almost still, but technically looping
            return .init(
                blobIntensity: 0.25, blobSpeed: 0.50, blobMovementScale: 0.55, blobBlur: 22, blobOpacity: 0.35,
                glyphScale: 0.84, glyphBlur: 10, glyphOpacity: 0.55, inkColor: ink.opacity(0.85),
                breatheAmp: 0.008, breatheSpeed: 0.40,
                rotateAmp: 0.3, rotateSpeed: 0.12,
                driftAmp: 0.4, driftSpeed: 0.18
            )
        }
    }
}

struct Rings: Equatable {
    var vms: Float
    var somatic: Float
    var psych: Float
    var urogenital: Float

    var array: [Float] { [vms, somatic, psych, urogenital] }
}

enum Phenotype: CaseIterable, Hashable {
    case cognitiveMoodDominant
    case classicTransition
    case vasomotorOnly
    case multiSystem
    case somaticDominant
    case urogenitalDominant
    case minimalSymptoms

    var displayName: String {
        switch self {
        case .cognitiveMoodDominant: return "1) Cognitive–Mood Dominant"
        case .classicTransition:     return "2) Classic Transition"
        case .vasomotorOnly:         return "3) Vasomotor-Only"
        case .multiSystem:           return "4) Multi-System"
        case .somaticDominant:       return "5) Somatic-Dominant"
        case .urogenitalDominant:    return "6) Urogenital-Dominant"
        case .minimalSymptoms:       return "7) Minimal Symptoms"
        }
    }

    // ✅ Used by Metal center archetype signatures
    var shaderIndex: Int {
        switch self {
        case .cognitiveMoodDominant: return 0
        case .classicTransition:     return 1
        case .vasomotorOnly:         return 2
        case .multiSystem:           return 3
        case .somaticDominant:       return 4
        case .urogenitalDominant:    return 5
        case .minimalSymptoms:       return 6
        }
    }

    var rings: Rings {
        switch self {
        case .cognitiveMoodDominant:
            return Rings(vms: 0.15, somatic: 0.30, psych: 0.90, urogenital: 0.15)
        case .classicTransition:
            return Rings(vms: 0.85, somatic: 0.85, psych: 0.70, urogenital: 0.35)
        case .vasomotorOnly:
            return Rings(vms: 1.00, somatic: 0.15, psych: 0.15, urogenital: 0.15)
        case .multiSystem:
            return Rings(vms: 0.80, somatic: 0.85, psych: 0.80, urogenital: 0.60)
        case .somaticDominant:
            return Rings(vms: 0.35, somatic: 1.00, psych: 0.30, urogenital: 0.20)
        case .urogenitalDominant:
            return Rings(vms: 0.20, somatic: 0.20, psych: 0.20, urogenital: 1.00)
        case .minimalSymptoms:
            return Rings(vms: 0.08, somatic: 0.08, psych: 0.08, urogenital: 0.08)
        }
    }
}
