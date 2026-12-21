import Foundation
import UserNotifications

public enum Reminder {
    public static let onKey = "reminderOn"
    public static let minutesKey = "reminderMinutes"
    public static let defaultMinutes = 21 * 60
    public static let identifier = "daily-habit-reminder"

    /// 하루(0~1439분) 안으로 접는다.
    public static func clampMinutes(_ minutes: Int) -> Int {
        ((minutes % 1440) + 1440) % 1440
    }

    public static func components(minutes: Int) -> DateComponents {
        let m = clampMinutes(minutes)
        return DateComponents(hour: m / 60, minute: m % 60)
    }

    /// now 다음에 오는 알림 시각.
    public static func nextFire(after now: Date, minutes: Int, calendar: Calendar = .current) -> Date {
        calendar.nextDate(after: now, matching: components(minutes: minutes), matchingPolicy: .nextTime) ?? now
    }

    public static func message(remaining: Int) -> String {
        remaining <= 0 ? "오늘 습관을 모두 끝냈어요" : "오늘 습관 \(remaining)개가 남았어요"
    }

    /// 권한을 받고 매일 같은 시각 알림을 하나만 걸어 둔다.
    @discardableResult
    public static func schedule(minutes: Int) async -> Bool {
        let center = UNUserNotificationCenter.current()
        let granted = (try? await center.requestAuthorization(options: [.alert, .sound])) ?? false
        guard granted else { return false }
        center.removePendingNotificationRequests(withIdentifiers: [identifier])
        let content = UNMutableNotificationContent()
        content.title = "습관"
        content.body = "오늘 습관을 체크할 시간이에요"
        let trigger = UNCalendarNotificationTrigger(dateMatching: components(minutes: minutes), repeats: true)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        do {
            try await center.add(request)
            return true
        } catch {
            return false
        }
    }

    public static func cancel() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
