import WidgetKit
import SwiftUI
import HabitCore

struct HabitEntry: TimelineEntry {
    let date: Date
    let text: String
    let week: String?
    let dots: [WidgetDot]
}

struct HabitProvider: TimelineProvider {
    func placeholder(in context: Context) -> HabitEntry {
        HabitEntry(date: .now, text: "2/3", week: "이번 주 60%",
                   dots: [WidgetDot(color: .green, done: true), WidgetDot(color: .blue, done: true), WidgetDot(color: .pink, done: false)])
    }

    func getSnapshot(in context: Context, completion: @escaping (HabitEntry) -> Void) {
        completion(current())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<HabitEntry>) -> Void) {
        let entry = current()
        // 자정이 지나면 완료 수·점이 비고 주간 줄은 앱을 열 때까지 숨겨야 해서 다음 날 0시에 다시 그림
        let midnight = Calendar.current.startOfDay(for: Date().addingTimeInterval(86_400))
        completion(Timeline(entries: [entry], policy: .after(midnight)))
    }

    private func current() -> HabitEntry {
        let snapshot = WidgetSnapshot.load(from: UserDefaults(suiteName: WidgetSnapshot.appGroup))
        return HabitEntry(date: .now,
                          text: WidgetSnapshot.label(snapshot, today: .now),
                          week: WidgetSnapshot.weekLabel(snapshot, today: .now),
                          dots: snapshot?.dots(today: .now) ?? [])
    }
}

struct HabitWidgetView: View {
    let entry: HabitEntry

    var body: some View {
        VStack(spacing: 4) {
            Text("오늘 습관")
                .font(.caption)
                .foregroundStyle(.secondary)
            Text(entry.text)
                .font(.title2.bold())
            if !entry.dots.isEmpty {
                HStack(spacing: 4) {
                    ForEach(Array(entry.dots.enumerated()), id: \.offset) { _, dot in
                        if dot.done {
                            Circle().fill(dot.color.color).frame(width: 8, height: 8)
                        } else {
                            Circle().stroke(dot.color.color, lineWidth: 1.5).frame(width: 8, height: 8)
                        }
                    }
                }
            }
            if let week = entry.week {
                Text(week)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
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
        .description("오늘 체크한 습관 수와 이번 주 달성률")
        .supportedFamilies([.systemSmall])
    }
}
