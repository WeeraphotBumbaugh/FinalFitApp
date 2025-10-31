//
//  FinalFitAppApp.swift
//  FinalFitApp Watch App
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//
import SwiftUI

@main
struct FinalFitApp: App {
    @Environment(\.scenePhase) private var phase
    @StateObject private var heart = HeartRateVM()
    @StateObject private var motion = MotionVM()

    var body: some Scene {
        WindowGroup {
            NavigationStack {
                GlanceView()
                    .environmentObject(heart)
                    .environmentObject(motion)
            }
        }
        .onChange(of: phase) { _, newPhase in
            switch newPhase {
            case .active:
                heart.resumeIfNeeded()
                motion.resumeIfNeeded()
            case .inactive, .background:
                heart.pause()
                motion.pause()
            @unknown default: break
            }
        }
    }
}
