import SwiftUI

public struct SettingsView: View {
    @AppStorage(WeekStart.key) private var weekStartRaw: Int = WeekStart.defaultValue().rawValue

    public init() {}

    private var weekStart: WeekStart { WeekStart.resolve(stored: weekStartRaw) }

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
        }
        .navigationTitle("설정")
    }
}
