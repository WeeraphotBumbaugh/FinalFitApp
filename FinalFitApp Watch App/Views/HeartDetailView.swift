//
//  HeartDetailView.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//
import SwiftUI
import WatchKit

struct HeartDetailView: View {
    @EnvironmentObject var heart: HeartRateVM

    // simple size-aware scaler for 40mm vs larger watches
    private var isSmall: Bool { WKInterfaceDevice.current().screenBounds.width < 170 }
    private func numSize() -> CGFloat { isSmall ? 36 : 44 }

    var body: some View {
        VStack(spacing: 12) {
            Text("Heart Rate")
                .font(isSmall ? .headline : .title3.weight(.semibold))

            Text((heart.bpmText == "--" ? "--" : heart.bpmText) + " BPM")
                .font(.system(size: numSize(), weight: .bold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .voMetric("Heart rate", value: heart.bpm.map { "\($0) BPM" } ?? "No reading")

            Text(foot())
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            HStack(spacing: 10) {
                Button(primaryTitle()) { primaryAction() }.buttonStyle(.borderedProminent)
                Button("Stop") { heart.stop() }.buttonStyle(.bordered)
            }
            Spacer(minLength: 0)
        }
        .padding()
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { if case .idle = heart.status { heart.start() } }
    }

    private func foot() -> String {
        switch heart.status {
        case .running: return "Live"
        case .paused:  return "Paused"
        case .idle:    return "Ready"
        case .ended:   return "Ended"
        case .noData(let m): return m
        case .notAuthorized(let m): return m
        }
    }
    private func primaryTitle() -> String { heart.status == .running ? "Pause" : "Start" }
    private func primaryAction() { heart.status == .running ? heart.pause() : heart.start() }
}
