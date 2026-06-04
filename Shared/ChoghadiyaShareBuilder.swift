//
//  ChoghadiyaShareBuilder.swift
//

import Foundation

public enum ChoghadiyaShareBuilder {

    public static func build(day: DayChoghadiya, kaal: DayKaal?) -> String {
        var lines: [String] = []

        let dateFmt = DateFormatter()
        dateFmt.dateStyle = .full
        dateFmt.timeStyle = .none
        lines.append("🌅 Shubh Choghadiya — \(dateFmt.string(from: day.date))")
        lines.append("")

        lines.append("☀️ \(nls("daylist.day"))")
        lines += day.daySlots.map(slotLine)

        lines.append("")
        lines.append("🌙 \(nls("daylist.night"))")
        lines += day.nightSlots.map(slotLine)

        if let kaal {
            lines.append("")
            lines.append("⚠️ \(nls("kaal.title"))")
            for p in kaal.all {
                lines.append("  • \(p.kind.localizedName)   \(time(p.start)) – \(time(p.end))")
            }
        }

        lines.append("")
        lines.append(nls("share.footer"))

        return lines.joined(separator: "\n")
    }

    // MARK: - Private

    private static func slotLine(_ slot: ChoghadiyaSlot) -> String {
        let badge = slot.name.quality == .good ? " ✨" : ""
        return "  • \(slot.name.localizedName)   \(time(slot.start)) – \(time(slot.end))\(badge)"
    }

    private static func time(_ date: Date) -> String {
        let fmt = DateFormatter()
        fmt.timeStyle = .short
        fmt.dateStyle = .none
        return fmt.string(from: date)
    }

    private static func nls(_ key: String) -> String {
        NSLocalizedString(key, comment: "")
    }
}
