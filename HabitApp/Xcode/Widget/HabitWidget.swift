import WidgetKit
import SwiftUI
import HabitCore

struct HabitEntry: TimelineEntry {
    let date: Date
    let done: Int
    let total: Int
}

struct HabitProvider: TimelineProvider {
    func placeholder(in context: Context) -> HabitEntry {
        HabitEntry(date: .now, done: 2, total: 3)
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitEntry>) -> Void) {
        // App Group 연결 전이라 아직 고정 값
        let entry = HabitEntry(date: .now, done: 0, total: 0)
        completion(Timeline(entries: [entry], policy: .after(Date().addingTimeInterval(3600))))
    }
}

struct HabitWidgetView: View {
    let entry: HabitEntry

    var body: some View {
        VStack(spacing: 4) {
            Text("오늘 습관")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(TodaySummary.label(done: entry.done, total: entry.total))
                .font(.title2.bold())
        }
        .containerBackground(.fill.tertiary, for: .widget)
    }
}

@main
struct HabitWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "HabitWidget", provider: HabitProvider()) { entry in
            HabitWidgetView(entry: entry)
        }
        .configurationDisplayName("오늘 습관")
        .description("오늘 체크한 습관 수")
        .supportedFamilies([.systemSmall])
    }
}
