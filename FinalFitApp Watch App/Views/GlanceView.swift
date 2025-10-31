//
//  GlanceView.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//

import SwiftUI

struct GlanceView: View {
    @EnvironmentObject var heart: HeartRateVM
    @EnvironmentObject var motion: MotionVM

    // Treat both "Live" and "Demo" as running on the simulator
    private var stepsRunning: Bool { ["Live", "Demo"].contains(motion.status) }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                NavigationLink {
                    HeartDetailView().environmentObject(heart)
                } label: {
                    MetricCard(
                        title: "Heart",
                        value: heart.bpmText,
                        footnote: heartFootnote()
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)

                NavigationLink {
                    StepsDetailView().environmentObject(motion)
                } label: {
                    MetricCard(
                        title: "Steps",
                        value: motion.stepsText,
                        footnote: stepsFootnote()
                    )
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 12)

            // Controls
            HStack(spacing: 10) {
                Button(heart.status == .running ? "Pause HR" : "Start HR") { heartAction() }
                    .accessibilityHint(Text(heart.status == .running ? "Pauses heart rate updates" : "Starts live heart rate"))
                    .buttonStyle(.borderedProminent)
                    .controlSize(.regular)
                    .frame(maxWidth: .infinity)

                Button(stepsRunning ? "Pause Steps" : "Start Steps") { stepsAction() }
                    .accessibilityHint(Text(stepsRunning ? "Pauses step counting" : "Starts step counting"))
                    .buttonStyle(.bordered)
                    .controlSize(.regular)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, 12)

            Spacer(minLength: 0)
        }
        .padding(.vertical, 6)
        .onAppear {
            if case .idle = heart.status { heart.start() }
            if motion.status == "Not started" { motion.start() }
        }
        .onDisappear {
            heart.pause()
            motion.pause()
        }
    }

    private func heartFootnote() -> String {
        switch heart.status {
        case .running: return "Live"
        case .paused:  return "Paused"
        case .idle:    return "Ready"
        case .ended:   return "Ended"
        case .noData(let m): return m
        case .notAuthorized(let m): return m
        }
    }

    private func stepsFootnote() -> String {
        if motion.status == "Not available" { return "Not available" }
        if motion.status == "Not authorized" { return "Not authorized" }
        // Show "Demo" text but keep logic treating it as running
        if motion.status == "Demo" { return "Demo" }
        return motion.cadenceText == "--" ? "Updating" : "~\(motion.cadenceText) spm"
    }

    private func heartAction() {
        heart.status == .running ? heart.pause() : heart.start()
    }

    private func stepsAction() {
        stepsRunning ? motion.pause() : motion.start()
    }
}
