import SwiftUI
import SwiftData
#if os(iOS)
import UIKit
#endif

public struct SettingsView: View {
    @Query private var habits: [Habit]
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue
    @AppStorage(Reminder.onKey) private var reminderOn: Bool = false
    @AppStorage(Reminder.minutesKey) private var reminderMinutes: Int = Reminder.defaultMinutes
    @State private var permissionDenied = false
    @Environment(\.openURL) private var openURL

    public init() {}

    private var weekStart: WeekStart { WeekStart.resolve(stored: weekStartRaw) }

    private var reminderTime: Binding<Date> {
        Binding(
            get: {
                let c = Reminder.components(minutes: reminderMinutes)
                return Calendar.current.date(bySettingHour: c.hour ?? 21, minute: c.minute ?? 0, second: 0, of: .now) ?? .now
            },
            set: { date in
                let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                reminderMinutes = Reminder.clampMinutes((c.hour ?? 0) * 60 + (c.minute ?? 0))
            }
        )
    }

    public var body: some View {
        Form {
            Section {
                Picker("주 시작 요일", selection: $weekStartRaw) {
                    ForEach(WeekStart.allCases, id: \.rawValue) { day in
                        Text(day.label).tag(day.rawValue)
                    }
                }
            } footer: {
                VStack(alignment: .leading, spacing: 4) {
                    Text("이번 주 달성률은 \(weekStart.label)부터 오늘까지로 셉니다.")
                    if !WeekStart.regionMatches() {
                        Text("기기 지역 설정은 다른 요일로 주를 시작해요. 앱에서는 일요일과 월요일 중에서 고를 수 있어요.")
                    }
                }
            }
            Section {
                Toggle("매일 알림", isOn: $reminderOn)
                if reminderOn {
                    DatePicker("알림 시각", selection: reminderTime, displayedComponents: .hourAndMinute)
                }
            } footer: {
                if permissionDenied {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("알림 권한이 꺼져 있어요. 기기 설정에서 알림을 켜 주세요.")
                        #if os(iOS)
                        Button("설정 열기") {
                            if let url = URL(string: UIApplication.openSettingsURLString) {
                                openURL(url)
                            }
                        }
                        #endif
                    }
                }
            }
        }
        .navigationTitle("설정")
        .onChange(of: weekStartRaw) { _, newValue in
            // 요일을 바꾸면 위젯도 그 자리에서 새 기준으로 다시 저장
            WidgetRefresh.run(habits: habits, storedWeekStart: newValue)
        }
        .onChange(of: reminderOn) { _, on in
            Task { await apply(on: on) }
        }
        .onChange(of: reminderMinutes) { _, _ in
            guard reminderOn else { return }
            Task { await apply(on: true) }
        }
    }

    @MainActor
    private func apply(on: Bool) async {
        if on {
            let ok = await Reminder.schedule(minutes: reminderMinutes)
            permissionDenied = !ok
            if !ok { reminderOn = false }
        } else {
            Reminder.cancel()
        }
    }
}
