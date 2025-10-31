//
//  HeartRateStreaming.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//

import Foundation
import HealthKit

protocol HeartRateStreaming: AnyObject {
    var bpmPublisher: Published<Int?>.Publisher { get }
    var statePublisher: Published<HKWorkoutSessionState>.Publisher { get }
    func start() throws
    func pause()
    func resume()
    func end()
}
