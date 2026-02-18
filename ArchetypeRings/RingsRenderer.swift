import Foundation
import MetalKit
import simd

final class RingsRenderer: NSObject, MTKViewDelegate {
    private var device: MTLDevice!
    private var queue: MTLCommandQueue!
    private var pipeline: MTLRenderPipelineState!

    private var time: Float = 0

    private var currentRings = SIMD4<Float>(0.2, 0.2, 0.2, 0.2)
    private var fromRings    = SIMD4<Float>(0.2, 0.2, 0.2, 0.2)
    private var toRings      = SIMD4<Float>(0.2, 0.2, 0.2, 0.2)

    private var animStartTime: Float = 0
    private var animDuration: Float = 1.1
    private var animating: Bool = false

    private var archetypeIndex: Float = 0   // ✅ 0..6

    struct Uniforms {
        var time: Float
        var resolution: SIMD2<Float>
        var rings: SIMD4<Float>
        var archetypeIndex: Float
        var _pad: SIMD3<Float> = .zero
    }

    func configure(_ view: MTKView) {
        guard let d = view.device else {
            print("❌ No Metal device on MTKView")
            return
        }
        device = d
        queue = d.makeCommandQueue()

        guard let library = d.makeDefaultLibrary() else {
            print("❌ makeDefaultLibrary() = nil. Revisar Target Membership del .metal y Build Phases.")
            return
        }

        guard let v = library.makeFunction(name: "vertex_main") else {
            print("❌ vertex_main not found in metallib. Nombre de función o .metal no compiló.")
            return
        }

        guard let f = library.makeFunction(name: "fragment_rings") else {
            print("❌ fragment_rings not found in metallib. Nombre de función o .metal no compiló.")
            return
        }

        let desc = MTLRenderPipelineDescriptor()
        desc.vertexFunction = v
        desc.fragmentFunction = f
        desc.colorAttachments[0].pixelFormat = view.colorPixelFormat

        // blending
        let a = desc.colorAttachments[0]!
        a.isBlendingEnabled = true
        a.rgbBlendOperation = .add
        a.alphaBlendOperation = .add
        a.sourceRGBBlendFactor = .sourceAlpha
        a.sourceAlphaBlendFactor = .sourceAlpha
        a.destinationRGBBlendFactor = .oneMinusSourceAlpha
        a.destinationAlphaBlendFactor = .oneMinusSourceAlpha

        do {
            pipeline = try d.makeRenderPipelineState(descriptor: desc)
        } catch {
            print("❌ makeRenderPipelineState failed: \(error)")
            return
        }

        view.delegate = self
        print("✅ Metal pipeline ready")
    }

    func setRings(_ r: Rings) {
        let next = SIMD4<Float>(r.vms, r.somatic, r.psych, r.urogenital)
        if next == toRings { return }

        fromRings = currentRings
        toRings = next
        animStartTime = time
        animating = true
    }

    func setArchetypeIndex(_ idx: Int) {
        archetypeIndex = Float(max(0, min(6, idx)))
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard
            let pass = view.currentRenderPassDescriptor,
            let drawable = view.currentDrawable,
            let cmd = queue.makeCommandBuffer(),
            let enc = cmd.makeRenderCommandEncoder(descriptor: pass)
        else { return }

        time += 1.0 / Float(view.preferredFramesPerSecond)

        if animating {
            let elapsed = time - animStartTime
            let x = max(0, min(1, elapsed / animDuration))
            let t = x * x * (3 - 2 * x) // smoothstep
            currentRings = simd_mix(fromRings, toRings, SIMD4<Float>(repeating: t))

            if x >= 1 {
                currentRings = toRings
                animating = false
            }
        }

        let res = SIMD2<Float>(Float(view.drawableSize.width), Float(view.drawableSize.height))
        var u = Uniforms(
            time: time,
            resolution: res,
            rings: currentRings,
            archetypeIndex: archetypeIndex
        )

        enc.setRenderPipelineState(pipeline)
        enc.setFragmentBytes(&u, length: MemoryLayout<Uniforms>.stride, index: 0)

        // ✅ IMPORTANT: your vertex shader is a 3-vertex fullscreen triangle
        enc.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)

        enc.endEncoding()
        cmd.present(drawable)
        cmd.commit()
    }
}
