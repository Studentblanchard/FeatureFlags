import EventKit
import Combine

@MainActor
final class CalendarService: ObservableObject {
    @Published var events: [CalendarEvent] = []
    @Published var hasAccess = false

    private let store = EKEventStore()
    private var refreshTimer: Timer?

    func requestAccess() async {
        do {
            let granted = try await store.requestFullAccessToEvents()
            hasAccess = granted
            if granted {
                fetchTodaysEvents()
                startAutoRefresh()
            }
        } catch {
            hasAccess = false
        }
    }

    func fetchTodaysEvents() {
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: Date())
        let endOfDay = calendar.date(byAdding: .day, value: 1, to: startOfDay)!

        let predicate = store.predicateForEvents(withStart: startOfDay, end: endOfDay, calendars: nil)
        let ekEvents = store.events(matching: predicate)

        events = ekEvents
            .map { CalendarEvent(from: $0) }
            .sorted { $0.startDate < $1.startDate }
    }

    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.fetchTodaysEvents()
            }
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }
}
