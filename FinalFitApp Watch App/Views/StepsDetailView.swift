//
//  Untitled.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//
import SwiftUI
import WatchKit

struct StepsDetailView: View {
    @EnvironmentObject var motion: MotionVM

    private var isSmall: Bool { WKInterfaceDevice.current().screenBounds.width < 170 }
    private func numSize() -> CGFloat { isSmall ? 36 : 44 }

    var body: some View {
        VStack(spacing: 12) {
            Text("Steps")
                .font(isSmall ? .headline : .title3.weight(.semibold))

            Text(motion.stepsText)
                .font(.system(size: numSize(), weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .voMetric("Steps today", value: motion.stepsText)

            Text(cadenceLine())
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            HStack(spacing: 10) {
                Button(primaryTitle()) { primaryAction() }.buttonStyle(.borderedProminent)
                Button("Stop") { motion.stop() }.buttonStyle(.bordered)
            }
            Spacer(minLength: 0)
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if motion.status == "Not started" { motion.start() } }
    }

    private func cadenceLine() -> String {
        motion.cadenceText == "--" ? "Cadence n/a" : "Cadence ~\(motion.cadenceText) spm"
    }
    private func primaryTitle() -> String { motion.status == "Live" ? "Pause" : "Start" }
    private func primaryAction() { motion.status == "Live" ? motion.pause() : motion.start() }
}
