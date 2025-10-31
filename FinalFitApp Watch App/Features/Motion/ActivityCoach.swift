//
//  ActivityCoach.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//

import Foundation

/// Tiny, dependency-free coaching helper for MotionVM.
/// Returns short, friendly feedback based on cadence and recent step deltas.
struct ActivityCoach {
    var easyRange: ClosedRange<Double> = 60...89
    var targetRange: ClosedRange<Double> = 90...115
    var pushRange: ClosedRange<Double> = 116...999

    func message(cadenceSPM: Double?, recentStepDelta: Int) -> String {
        // No motion
        if recentStepDelta == 0 {
            return "Ready when you are"
        }
        // Stale cadence or unavailable
        guard let spm = cadenceSPM, spm.isFinite, spm > 0 else {
            return "Keep moving"
        }

        switch spm {
        case easyRange:
            return "Nice and easy"
        case targetRange:
            return "Locked in"
        case pushRange:
            return "Great pace"
        default:
            if spm < easyRange.lowerBound { return "Warm up" }
            return "Back it off a touch"
        }
    }
}
