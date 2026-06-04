//
//  LockInlineView.swift
//
//  #7  Tinted widget — Text is implicitly accentable in inline context;
//      wrapping in .widgetAccentable() ensures the slot name picks up
//      the system tint when the user has tinted lock-screen widgets.
//

import SwiftUI
import WidgetKit

struct LockInlineView: View {
    let entry: ChoghadiyaEntry

    var body: some View {
        // Inline accessory supports a single Text / Label row.
        // The system tints inline widgets automatically; .widgetAccentable
        // hints which portion should carry the accent in vibrant mode.
        Label {
            Text("\(entry.current.name.localizedName)  ·  ends \(entry.current.end.formatted(date: .omitted, time: .shortened))")
                .widgetAccentable()   // #7
        } icon: {
            Image(systemName: qualityIcon)
                .widgetAccentable()   // #7
        }
    }

    private var qualityIcon: String {
        switch entry.current.name.quality {
        case .good:    return "sun.max.fill"
        case .neutral: return "cloud.fill"
        case .bad:     return "cloud.rain.fill"
        }
    }
}
