import SwiftUI

struct GaugeRingView: View {
    let ratio: Double
    let remainingFormatted: String
    let labelText: String

    private var gaugeColor: Color {
        if ratio >= 1.0 { return Sol.red }
        if ratio >= 0.7 { return Sol.yellow }
        return Sol.cyan
    }

    var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(Sol.base02, lineWidth: 20)

            // Filled arc
            Circle()
                .trim(from: 0, to: min(ratio, 1.0))
                .stroke(gaugeColor, style: StrokeStyle(lineWidth: 20, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: ratio)

            // Overflow arc (dashed ring when over budget)
            if ratio > 1.0 {
                Circle()
                    .trim(from: 0, to: min(ratio - 1.0, 1.0))
                    .stroke(
                        Sol.red,
                        style: StrokeStyle(lineWidth: 8, lineCap: .round, dash: [6, 4])
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.spring(response: 0.6, dampingFraction: 0.8), value: ratio)
            }

            // Center text
            VStack(spacing: 4) {
                Text(remainingFormatted)
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundStyle(gaugeColor)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
                Text(labelText)
                    .font(.caption)
                    .foregroundStyle(Sol.base01)
            }
            .padding(40)
        }
        .frame(width: 260, height: 260)
    }
}

#Preview {
    VStack(spacing: 40) {
        GaugeRingView(ratio: 0.4, remainingFormatted: "$40.00", labelText: "left today")
        GaugeRingView(ratio: 0.8, remainingFormatted: "$13.00", labelText: "left today")
        GaugeRingView(ratio: 1.3, remainingFormatted: "$18.00", labelText: "over budget")
    }
    .padding()
    .background(Sol.base03)
    .preferredColorScheme(.dark)
}
