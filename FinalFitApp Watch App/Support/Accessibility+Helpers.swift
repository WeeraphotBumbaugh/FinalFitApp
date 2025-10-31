//
//  Accessibility+Helpers.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//
import SwiftUI

extension View {
    func voMetric(_ label: String, value: String) -> some View {
        self.accessibilityLabel(Text(label))
            .accessibilityValue(Text(value))
    }
}
