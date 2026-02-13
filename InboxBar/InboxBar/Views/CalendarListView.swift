import SwiftUI

struct CalendarListView: View {
    @ObservedObject var calendarService: CalendarService

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeaderView(
                icon: "calendar",
                title: "Today",
                badge: calendarService.events.count
            )

            if !calendarService.hasAccess {
                VStack(spacing: 8) {
                    Image(systemName: "calendar.badge.exclamationmark")
                        .font(.system(size: 24))
                        .foregroundColor(.secondary)
                    Text("Calendar access required")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Button("Grant Access") {
                        Task {
                            await calendarService.requestAccess()
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .controlSize(.small)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
            } else if calendarService.events.isEmpty {
                EmptyStateView(message: "No events today")
            } else {
                ForEach(calendarService.events) { event in
                    CalendarEventRowView(event: event)
                    if event.id != calendarService.events.last?.id {
                        Divider().padding(.leading, 44)
                    }
                }
            }
        }
    }
}

struct CalendarEventRowView: View {
    let event: CalendarEvent

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            RoundedRectangle(cornerRadius: 2)
                .fill(statusColor)
                .frame(width: 4, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(event.title)
                        .font(.system(size: 13, weight: .medium))
                        .lineLimit(1)
                    Spacer()
                    if event.isHappeningNow {
                        Text("NOW")
                            .font(.system(size: 9, weight: .bold))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.red.opacity(0.15))
                            .foregroundColor(.red)
                            .cornerRadius(3)
                    } else if event.isHappeningSoon {
                        Text("SOON")
                            .font(.system(size: 9, weight: .bold))
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(Color.orange.opacity(0.15))
                            .foregroundColor(.orange)
                            .cornerRadius(3)
                    }
                }

                Text(event.formattedTime)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)

                if let location = event.location, !location.isEmpty {
                    HStack(spacing: 3) {
                        Image(systemName: "location.fill")
                            .font(.system(size: 9))
                        Text(location)
                            .font(.system(size: 11))
                    }
                    .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            openInCalendar()
        }
    }

    private var statusColor: Color {
        if event.isHappeningNow { return .red }
        if event.isHappeningSoon { return .orange }
        return .blue
    }

    private func openInCalendar() {
        let timestamp = event.startDate.timeIntervalSinceReferenceDate
        if let url = URL(string: "ical://\(timestamp)") {
            NSWorkspace.shared.open(url)
        }
    }
}
