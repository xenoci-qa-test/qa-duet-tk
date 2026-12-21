import SwiftUI
import SwiftData
import WidgetKit
import HabitCore

@main
struct HabitTrackerApp: App {
    let container: ModelContainer = {
        do {
            return try ModelContainer(for: Habit.self)
        } catch {
            fatalError("습관 저장소를 열지 못했어요: \(error)")
        }
    }()
    @Environment(\.scenePhase) private var phase

    var body: some Scene {
        WindowGroup {
            HabitListView()
        }
        .modelContainer(container)
        .onChange(of: phase) { _, newPhase in
            if newPhase != .active { saveWidgetSnapshot() }
        }
    }

    @MainActor
    private func saveWidgetSnapshot() {
        let habits = (try? container.mainContext.fetch(FetchDescriptor<Habit>())) ?? []
        WidgetSnapshot.make(checkIns: habits.map(\.checkIns), today: .now)
            .save(to: UserDefaults(suiteName: WidgetSnapshot.appGroup))
        WidgetCenter.shared.reloadAllTimelines()
    }
}
