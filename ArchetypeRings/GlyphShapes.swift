import SwiftUI

struct SwirlGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) * 0.28
        p.addArc(center: c, radius: r, startAngle: .degrees(210), endAngle: .degrees(40), clockwise: false)
        p.addArc(center: c, radius: r*0.75, startAngle: .degrees(20), endAngle: .degrees(210), clockwise: true)
        return p
    }
}

struct OrbitGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) * 0.30
        p.addEllipse(in: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2))
        p.move(to: CGPoint(x: c.x - r*0.35, y: c.y))
        p.addLine(to: CGPoint(x: c.x + r*0.35, y: c.y))
        return p
    }
}

struct PulseGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: w*0.25, y: h*0.55))
        p.addCurve(to: CGPoint(x: w*0.50, y: h*0.45),
                   control1: CGPoint(x: w*0.33, y: h*0.35),
                   control2: CGPoint(x: w*0.42, y: h*0.70))
        p.addCurve(to: CGPoint(x: w*0.75, y: h*0.50),
                   control1: CGPoint(x: w*0.58, y: h*0.30),
                   control2: CGPoint(x: w*0.68, y: h*0.60))
        return p
    }
}

struct CellularGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) * 0.08
        let pts: [CGPoint] = [
            CGPoint(x: c.x - r*2.2, y: c.y - r*1.4),
            CGPoint(x: c.x + r*2.0, y: c.y - r*1.0),
            CGPoint(x: c.x - r*1.2, y: c.y + r*2.0),
            CGPoint(x: c.x + r*1.8, y: c.y + r*1.7),
            CGPoint(x: c.x,         y: c.y)
        ]
        for pt in pts {
            p.addEllipse(in: CGRect(x: pt.x - r, y: pt.y - r, width: r*2, height: r*2))
        }
        return p
    }
}

struct WavesGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        for k in 0..<3 {
            let y = h*(0.40 + CGFloat(k)*0.10)
            p.move(to: CGPoint(x: w*0.22, y: y))
            p.addCurve(to: CGPoint(x: w*0.78, y: y),
                       control1: CGPoint(x: w*0.38, y: y - h*0.07),
                       control2: CGPoint(x: w*0.62, y: y + h*0.07))
        }
        return p
    }
}

struct DropletGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        let w = rect.width, h = rect.height
        p.move(to: CGPoint(x: w*0.50, y: h*0.22))
        p.addCurve(to: CGPoint(x: w*0.22, y: h*0.55),
                   control1: CGPoint(x: w*0.38, y: h*0.28),
                   control2: CGPoint(x: w*0.25, y: h*0.40))
        p.addCurve(to: CGPoint(x: w*0.50, y: h*0.82),
                   control1: CGPoint(x: w*0.18, y: h*0.72),
                   control2: CGPoint(x: w*0.36, y: h*0.84))
        p.addCurve(to: CGPoint(x: w*0.78, y: h*0.55),
                   control1: CGPoint(x: w*0.64, y: h*0.84),
                   control2: CGPoint(x: w*0.82, y: h*0.72))
        p.addCurve(to: CGPoint(x: w*0.50, y: h*0.22),
                   control1: CGPoint(x: w*0.75, y: h*0.40),
                   control2: CGPoint(x: w*0.62, y: h*0.28))
        return p
    }
}

struct DotGlyph: Shape {
    func path(in rect: CGRect) -> Path {
        let r = min(rect.width, rect.height) * 0.08
        let c = CGPoint(x: rect.midX, y: rect.midY)
        return Path(ellipseIn: CGRect(x: c.x-r, y: c.y-r, width: r*2, height: r*2))
    }
}
//
//  GlyphShapes.swift
//  ArchetypeRings
//
//  Created by Caiu on 18/02/2026.
//

