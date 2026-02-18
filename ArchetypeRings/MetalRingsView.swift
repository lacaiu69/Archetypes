import SwiftUI
import MetalKit

struct MetalRingsView: UIViewRepresentable {
    var rings: Rings
    var archetypeIndex: Int

    func makeCoordinator() -> RingsRenderer {
        RingsRenderer()
    }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: MTLCreateSystemDefaultDevice())

        // Transparent
        view.isOpaque = false
        view.layer.isOpaque = false
        view.backgroundColor = .clear
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)

        view.framebufferOnly = false
        view.enableSetNeedsDisplay = false
        view.preferredFramesPerSecond = 60
        view.colorPixelFormat = .bgra8Unorm

        context.coordinator.configure(view)
        return view
    }

    func updateUIView(_ uiView: MTKView, context: Context) {
        context.coordinator.setRings(rings)
        context.coordinator.setArchetypeIndex(archetypeIndex)
    }
}
