//
//  LockRectangularView.swift
//
//  #7  Tinted widget — .widgetAccentable() on slot name and quality dot.
//  #11 Numeric content transition on the timer.
//

import SwiftUI
import WidgetKit

struct LockRectangularView: View {
    let entry: ChoghadiyaEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            // Row 1: quality dot + name + countdown
            HStack(spacing: 6) {
                Circle()
                    .fill(entry.current.name.color)
                    .frame(width: 7, height: 7)
                    .widgetAccentable()   // #7

                Text(entry.current.name.localizedName)
                    .font(.headline.weight(.bold))
                    .widgetAccentable()   // #7

                Text(timerInterval: entry.current.start...entry.current.end)
                    .font(.system(.caption, design: .monospaced))
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText(countsDown: true))  // #11
            }

            // Row 2: next slot
            if let n = entry.next {
                Text("Next: \(n.name.localizedName)  \(n.start.formatted(date: .omitted, time: .shortened))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
    }
}
