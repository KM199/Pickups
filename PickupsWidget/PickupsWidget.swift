//
//  PickupsWidget.swift
//  PickupsWidget
//
//  Created by Kai on 10/30/25.
//

import WidgetKit
import SwiftUI

struct Provider: TimelineProvider {
    /// App Group identifier for sharing data between app and widget
    private let appGroupID = "group.com.rczz.pickups"
    private let pickupCountKey = "todayPickups"
    
    private var userDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupID)
    }
    
    func placeholder(in context: Context) -> SimpleEntry {
        SimpleEntry(date: Date(), pickupCount: 42)
    }

    func getSnapshot(in context: Context, completion: @escaping (SimpleEntry) -> ()) {
        let count = userDefaults?.integer(forKey: pickupCountKey) ?? 0
        let entry = SimpleEntry(date: Date(), pickupCount: count)
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> ()) {
        // Read pickup count from App Group UserDefaults
        let count = userDefaults?.integer(forKey: pickupCountKey) ?? 0
        
        // Create a single entry with current count
        let entry = SimpleEntry(date: Date(), pickupCount: count)
        
        // Refresh every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
        
        completion(timeline)
    }
}

struct SimpleEntry: TimelineEntry {
    let date: Date
    let pickupCount: Int
}

struct PickupsWidgetEntryView: View {
    var entry: Provider.Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .accessoryInline:
            InlineView(pickupCount: entry.pickupCount)
        case .accessoryCircular:
            CircularView(pickupCount: entry.pickupCount)
        case .accessoryRectangular:
            RectangularView(pickupCount: entry.pickupCount)
        default:
            StandardView(pickupCount: entry.pickupCount)
        }
    }
    
    /// Inline widget view: "42 pickups"
    struct InlineView: View {
        let pickupCount: Int
        
        var body: some View {
            Text("\(pickupCount) pickups")
                .font(.body)
        }
    }
    
    /// Circular widget view: number on top, "pickups" below
    struct CircularView: View {
        let pickupCount: Int
        
        var body: some View {
            VStack(spacing: 2) {
                Text("\(pickupCount)")
                    .font(.system(size: 24, weight: .bold, design: .rounded))
                Text("pickups")
                    .font(.system(size: 9, weight: .medium))
                    .minimumScaleFactor(0.8)
            }
        }
    }
    
    /// Rectangular widget view: "Pickups today" + large number
    struct RectangularView: View {
        let pickupCount: Int
        
        var body: some View {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Pickups today")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Text("\(pickupCount)")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                }
                Spacer()
                Image(systemName: "hand.tap.fill")
                    .font(.title2)
                    .foregroundStyle(.secondary)
            }
        }
    }
    
    /// Standard widget view (for larger sizes)
    struct StandardView: View {
        let pickupCount: Int
        
        var body: some View {
            VStack(spacing: 12) {
                HStack {
                    Image(systemName: "hand.tap.fill")
                        .font(.title)
                        .foregroundStyle(.primary)
                    Spacer()
                }
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(pickupCount)")
                        .font(.system(size: 56, weight: .bold, design: .rounded))
                    Text("pickups today")
                        .font(.title3)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding()
        }
    }
}

struct PickupsWidget: Widget {
    let kind: String = "PickupsWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            if #available(iOS 17.0, *) {
                PickupsWidgetEntryView(entry: entry)
                    .containerBackground(.fill.tertiary, for: .widget)
            } else {
                PickupsWidgetEntryView(entry: entry)
                    .padding()
                    .background(Color(.systemBackground))
            }
        }
        .configurationDisplayName("Pickups")
        .description("Shows how many times you unlocked your iPhone today.")
        .supportedFamilies([
            .accessoryInline,
            .accessoryCircular,
            .accessoryRectangular,
            .systemSmall,
            .systemMedium
        ])
    }
}

// Previews for iOS 17.0+
@available(iOS 17.0, *)
#Preview(as: .accessoryInline) {
    PickupsWidget()
} timeline: {
    SimpleEntry(date: .now, pickupCount: 42)
    SimpleEntry(date: .now, pickupCount: 128)
}

@available(iOS 17.0, *)
#Preview(as: .accessoryCircular) {
    PickupsWidget()
} timeline: {
    SimpleEntry(date: .now, pickupCount: 42)
}

@available(iOS 17.0, *)
#Preview(as: .accessoryRectangular) {
    PickupsWidget()
} timeline: {
    SimpleEntry(date: .now, pickupCount: 42)
}

@available(iOS 17.0, *)
#Preview(as: .systemSmall) {
    PickupsWidget()
} timeline: {
    SimpleEntry(date: .now, pickupCount: 42)
}
