import SwiftUI

struct MenuBarView: View {
    @ObservedObject var mailService: MailService
    @ObservedObject var messagesService: MessagesService
    @ObservedObject var calendarService: CalendarService

    @State private var selectedTab: Tab = .all

    enum Tab: String, CaseIterable {
        case all = "All"
        case mail = "Mail"
        case messages = "Messages"
        case calendar = "Calendar"

        var icon: String {
            switch self {
            case .all: return "tray.full.fill"
            case .mail: return "envelope.fill"
            case .messages: return "message.fill"
            case .calendar: return "calendar"
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("InboxBar")
                    .font(.system(size: 14, weight: .bold))
                Spacer()
                Button(action: refreshAll) {
                    Image(systemName: "arrow.clockwise")
                        .font(.system(size: 12))
                }
                .buttonStyle(.plain)
                .help("Refresh all")
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)

            Divider()

            // Tab bar
            HStack(spacing: 2) {
                ForEach(Tab.allCases, id: \.self) { tab in
                    Button(action: { selectedTab = tab }) {
                        HStack(spacing: 4) {
                            Image(systemName: tab.icon)
                                .font(.system(size: 10))
                            Text(tab.rawValue)
                                .font(.system(size: 11))
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 5)
                        .background(selectedTab == tab ? Color.accentColor.opacity(0.15) : Color.clear)
                        .foregroundColor(selectedTab == tab ? .accentColor : .secondary)
                        .cornerRadius(6)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)

            Divider()

            // Content
            ScrollView {
                VStack(spacing: 0) {
                    switch selectedTab {
                    case .all:
                        CalendarListView(calendarService: calendarService)
                        Divider()
                        EmailListView(mailService: mailService)
                        Divider()
                        MessagesListView(messagesService: messagesService)
                    case .mail:
                        EmailListView(mailService: mailService)
                    case .messages:
                        MessagesListView(messagesService: messagesService)
                    case .calendar:
                        CalendarListView(calendarService: calendarService)
                    }
                }
            }
            .frame(maxHeight: 500)

            Divider()

            // Footer
            HStack {
                Button("Settings...") {
                    NSApp.sendAction(Selector(("showSettingsWindow:")), to: nil, from: nil)
                }
                .buttonStyle(.plain)
                .font(.system(size: 11))
                .foregroundColor(.secondary)

                Spacer()

                Button("Quit") {
                    NSApplication.shared.terminate(nil)
                }
                .buttonStyle(.plain)
                .font(.system(size: 11))
                .foregroundColor(.secondary)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
        }
        .frame(width: 360)
    }

    private func refreshAll() {
        mailService.fetchRecentEmails()
        messagesService.fetchRecentMessages()
        calendarService.fetchTodaysEvents()
    }
}
