//
//  HeartRateVM.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//

import Foundation
import Combine
import HealthKit

@MainActor
final class HeartRateVM: ObservableObject {
    enum Status: Equatable { case idle, running, paused, ended, noData(String), notAuthorized(String) }

    @Published private(set) var bpm: Int? = nil
    @Published private(set) var bpmText: String = "--"
    @Published private(set) var status: Status = .idle
    @Published private(set) var statusText: String = "Not started"

    private var cancellables = Set<AnyCancellable>()

    #if targetEnvironment(simulator)
    // Simulator: use your provided DemoHeartRateStream
    private let stream: HeartRateStreaming = DemoHeartRateStream()
    #else
    // Device: live session
    private let store = HKHealthStore()
    private var session: HKWorkoutSession?
    private var builder: HKLiveWorkoutBuilder?
    #endif

    // MARK: Controls
    func start() {
        #if targetEnvironment(simulator)
        wireDemoIfNeeded()
        do {
            try stream.start()
            status = .running
            statusText = "Live (Demo)"
        } catch {
            status = .noData("Demo error")
            statusText = "Demo error"
        }
        #else
        Task { await ensureAuthorizedAndStart() }
        #endif
    }

    func pause() {
        #if targetEnvironment(simulator)
        stream.pause()
        status = .paused
        statusText = "Paused"
        #else
        session?.pause()
        status = .paused
        statusText = "Paused"
        #endif
    }

    func resumeIfNeeded() {
        switch status {
        case .paused, .idle:
            #if targetEnvironment(simulator)
            stream.resume()
            status = .running
            statusText = "Live (Demo)"
            #else
            if session == nil { start() }
            else {
                session?.resume()
                status = .running
                statusText = "Live"
            }
            #endif
        default: break
        }
    }

    func stop() {
        #if targetEnvironment(simulator)
        stream.end()
        #else
        session?.end()
        builder?.endCollection(withEnd: Date()) { _, _ in }
        session = nil
        builder = nil
        #endif
        bpm = nil
        bpmText = "--"
        status = .ended
        statusText = "Ended"
    }

    // MARK: Demo wiring
    #if targetEnvironment(simulator)
    private var demoWired = false
    private func wireDemoIfNeeded() {
        guard !demoWired, let demo = stream as? DemoHeartRateStream else { return }
        demoWired = true
        demo.$bpm
            .removeDuplicates()
            .receive(on: RunLoop.main)
            .sink { [weak self] v in
                self?.bpm = v
                self?.bpmText = v.map(String.init) ?? "--"
            }
            .store(in: &cancellables)
        demo.$state
            .receive(on: RunLoop.main)
            .sink { [weak self] s in
                switch s {
                case .running: self?.status = .running; self?.statusText = "Live (Demo)"
                case .paused:  self?.status = .paused;  self?.statusText = "Paused"
                case .ended:   self?.status = .ended;   self?.statusText = "Ended"
                default: break
                }
            }
            .store(in: &cancellables)
    }
    #endif

    // MARK: Device (HealthKit live)
    #if !targetEnvironment(simulator)
    private func ensureAuthorizedAndStart() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            status = .noData("Health data not available")
            statusText = "No Health data"
            return
        }
        let hrType = HKObjectType.quantityType(forIdentifier: .heartRate)!
        do {
            try await store.requestAuthorization(toShare: [], read: [hrType])
        } catch {
            status = .notAuthorized("Health authorization failed")
            statusText = "Not authorized"
            return
        }
        do { try startWorkoutSession() }
        catch {
            status = .noData("Unable to start session")
            statusText = "Session error"
        }
    }

    private func startWorkoutSession() throws {
        let cfg = HKWorkoutConfiguration()
        cfg.activityType = .other
        cfg.locationType = .indoor

        let session = try HKWorkoutSession(healthStore: store, configuration: cfg)
        let builder = session.associatedWorkoutBuilder()
        builder.dataSource = HKLiveWorkoutDataSource(healthStore: store, workoutConfiguration: cfg)

        session.delegate = self
        builder.delegate = self

        self.session = session
        self.builder = builder

        let start = Date()
        session.startActivity(with: start)
        builder.beginCollection(withStart: start) { _, _ in }

        status = .running
        statusText = "Live"
    }
    #endif
}

#if !targetEnvironment(simulator)
extension HeartRateVM: HKWorkoutSessionDelegate, HKLiveWorkoutBuilderDelegate {
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}

    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let hrType = HKQuantityType.quantityType(forIdentifier: .heartRate)!
        guard collectedTypes.contains(hrType),
              let stats = workoutBuilder.statistics(for: hrType),
              let qty = stats.mostRecentQuantity()
        else { return }
        let newBPM = Int(qty.doubleValue(for: HKUnit.count().unitDivided(by: .minute())))
        if newBPM != bpm {
            bpm = newBPM
            bpmText = String(newBPM)
        }
    }

    func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: Error) {
        status = .noData("Session error")
        statusText = "Session error"
    }

    func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState,
                        from fromState: HKWorkoutSessionState, date: Date) {
        switch toState {
        case .running: status = .running; statusText = "Live"
        case .paused:  status = .paused;  statusText = "Paused"
        case .ended:   status = .ended;   statusText = "Ended"
        default: break
        }
    }
}
#endif
