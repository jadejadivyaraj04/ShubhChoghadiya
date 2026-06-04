//
//  LockCircularView.swift
//
//  Premium UI pass:
//  #8  Three-segment outer ring — faint quality-coloured arcs (20 % opacity,
//      120° each) represent the next 3 slots so you can read upcoming quality
//      at a glance from the lock screen.
//  (+ previously: QualityArc progress stroke, widgetAccentable, timer transition)
//

import SwiftUI
import WidgetKit

struct LockCircularView: View {
    let entry: ChoghadiyaEntry

    var body: some View {
        ZStack {

            // ── #8 Three upcoming-quality segments (outermost ring) ────────
            // Each segment spans 120° of the full circle at the outer radius.
            // They sit behind everything else and read as a faint preview of
            // what quality is coming up after the current slot.
            ForEach(Array(upcomingSegments.enumerated()), id: \.offset) { idx, seg in
                SegmentArc(
                    startDegrees: Double(idx) * 120 - 90,
                    endDegrees:   Double(idx) * 120 - 90 + 118   // 2° gap between segments
                )
                .stroke(
                    seg.color.opacity(0.22),
                    style: StrokeStyle(lineWidth: 3, lineCap: .butt)
                )
            }

            // ── Grey progress track ────────────────────────────────────────
            Circle()
                .stroke(Color.secondary.opacity(0.20), lineWidth: 4)

            // ── Quality-coloured progress arc ─────────────────────────────
            QualityArc(progress: progress)
                .stroke(
                    entry.current.name.color,
                    style: StrokeStyle(lineWidth: 4, lineCap: .round)
                )
                .widgetAccentable()

            // ── Centre: full name (auto-shrinks) + countdown ─────────────
            VStack(spacing: 2) {
                Text(entry.current.name.localizedName)
                    .font(.system(size: 13, weight: .bold, design: .rounded))
                    .foregroundStyle(entry.current.name.color)
                    .widgetAccentable()
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)

                Text(timerInterval: entry.current.start...entry.current.end)
                    .font(.system(size: 10, design: .monospaced).weight(.medium))
                    .foregroundStyle(.secondary)
                    .contentTransition(.numericText(countsDown: true))
            }
        }
    }

    // MARK: - Helpers

    private var progress: Double {
        let total = entry.current.duration
        let done  = entry.date.timeIntervalSince(entry.current.start)
        return max(0, min(1, done / total))
    }

    /// Up to 3 upcoming slots (colours only) for the outer ring segments.
    private var upcomingSegments: [Choghadiya] {
        Array(
            entry.day.allSlots
                .filter { $0.start > entry.date }
                .prefix(3)
                .map { $0.name }
        )
    }
}

// MARK: - Shapes

/// Clockwise arc from 12-o'clock, filling `progress` of the full circle.
private struct QualityArc: Shape {
    var progress: Double

    var animatableData: Double {
        get { progress }
        set { progress = newValue }
    }

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = (min(rect.width, rect.height) / 2) - 3
        let start  = Angle(degrees: -90)
        let end    = Angle(degrees: -90 + 360 * progress)
        var path   = Path()
        path.addArc(center: center, radius: radius,
                    startAngle: start, endAngle: end, clockwise: false)
        return path
    }
}

/// A fixed arc spanning `startDegrees`…`endDegrees` at the outermost radius
/// — used for the three upcoming-quality segment ring (#8).
private struct SegmentArc: Shape {
    let startDegrees: Double
    let endDegrees:   Double

    func path(in rect: CGRect) -> Path {
        // Outer ring sits 1 pt outside the main track so the layers are distinct.
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let radius = (min(rect.width, rect.height) / 2) - 0.5
        var path   = Path()
        path.addArc(center: center, radius: radius,
                    startAngle: .degrees(startDegrees),
                    endAngle:   .degrees(endDegrees),
                    clockwise:  false)
        return path
    }
}
