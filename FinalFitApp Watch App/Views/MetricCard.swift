//
//  MetricCard.swift
//  FinalFitApp
//
//  Created by Weeraphot Bumbaugh on 10/27/25.
//
import SwiftUI

struct MetricCard: View {
    let title: String
    let value: String
    let footnote: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption2.weight(.medium))
                .foregroundStyle(.secondary)

            Text(value)
                .font(.system(size: 36, weight: .semibold, design: .rounded))
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .layoutPriority(1)

            if let f = footnote {
                Text(f)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 10)
        .background(Color.clear)
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.12), lineWidth: 1)
        )
        .contentShape(Rectangle())
    }
}
