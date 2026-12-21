import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

/// 목록·설정 어디서 위젯을 갱신해도 같은 숫자가 나오도록 계산을 한곳에 모음
public enum WidgetRefresh {
    /// 보관한 습관은 어디서 불러도 위젯에 안 들어가게 여기서 거름
    public static func snapshot(habits: [Habit], today: Date, storedWeekStart: Int?,
                                calendar: Calendar = .current) -> WidgetSnapshot {
        let shown = HabitArchive.active(habits)
        return WidgetSnapshot.make(checkIns: shown.map(\.checkIns),
                                   createdAts: shown.map(\.createdAt),
                                   colorNames: shown.map(\.colorName),
                                   today: today,
                                   weekStart: WeekStart.resolve(stored: storedWeekStart, calendar: calendar),
                                   calendar: calendar)
    }

    /// 계산해서 App Group 에 저장하고 위젯을 다시 그림
    @discardableResult
    public static func run(habits: [Habit], storedWeekStart: Int?, today: Date = .now,
                           defaults: UserDefaults? = UserDefaults(suiteName: WidgetSnapshot.appGroup),
                           calendar: Calendar = .current) -> WidgetSnapshot {
        let s = snapshot(habits: habits, today: today, storedWeekStart: storedWeekStart, calendar: calendar)
        s.save(to: defaults)
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
        return s
    }
}
