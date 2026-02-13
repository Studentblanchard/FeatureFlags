import Foundation
import EventKit

struct CalendarEvent: Identifiable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let location: String?
    let calendarName: String
    let calendarColor: String
    let isAllDay: Bool

    var formattedTime: String {
        if isAllDay {
            return "All Day"
        }
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }

    var isHappeningSoon: Bool {
        let now = Date()
        let thirtyMinutes: TimeInterval = 30 * 60
        return startDate.timeIntervalSince(now) > 0
            && startDate.timeIntervalSince(now) <= thirtyMinutes
    }

    var isHappeningNow: Bool {
        let now = Date()
        return now >= startDate && now <= endDate
    }

    init(from ekEvent: EKEvent) {
        self.id = ekEvent.eventIdentifier ?? UUID().uuidString
        self.title = ekEvent.title ?? "Untitled"
        self.startDate = ekEvent.startDate
        self.endDate = ekEvent.endDate
        self.location = ekEvent.location
        self.calendarName = ekEvent.calendar?.title ?? "Calendar"
        self.calendarColor = ""
        self.isAllDay = ekEvent.isAllDay
    }

    init(id: String, title: String, startDate: Date, endDate: Date,
         location: String?, calendarName: String, calendarColor: String, isAllDay: Bool) {
        self.id = id
        self.title = title
        self.startDate = startDate
        self.endDate = endDate
        self.location = location
        self.calendarName = calendarName
        self.calendarColor = calendarColor
        self.isAllDay = isAllDay
    }
}
