import SwiftUI

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let r = Double((int >> 16) & 0xFF) / 255.0
        let g = Double((int >> 8) & 0xFF) / 255.0
        let b = Double(int & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}

struct ContentView: View {
    @State private var selected: Phenotype = .cognitiveMoodDominant

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                MetalRingsView(
                    rings: selected.rings,
                    archetypeIndex: selected.shaderIndex
                )
                .frame(height: 280)
                .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                CenterGlyphView(phenotype: selected)
                    .frame(height: 280)
                .allowsHitTesting(false)}
            .padding(.horizontal)

            Picker("Phenotype", selection: $selected) {
                ForEach(Phenotype.allCases, id: \.self) { p in
                    Text(p.displayName).tag(p)
                }
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .padding(.horizontal)

            Spacer()
        }
        .padding(.top, 20)
        .background(Color.black.opacity(0.03))
    }
}
