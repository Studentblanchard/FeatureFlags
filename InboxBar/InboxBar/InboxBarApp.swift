import SwiftUI

@main
struct InboxBarApp: App {
    @StateObject private var mailService = MailService()
    @StateObject private var messagesService = MessagesService()
    @StateObject private var calendarService = CalendarService()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView(
                mailService: mailService,
                messagesService: messagesService,
                calendarService: calendarService
            )
        } label: {
            MenuBarLabelView(
                unreadEmails: mailService.unreadCount,
                unreadMessages: messagesService.unreadCount
            )
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView()
        }
    }
}

struct MenuBarLabelView: View {
    let unreadEmails: Int
    let unreadMessages: Int

    private var totalUnread: Int {
        unreadEmails + unreadMessages
    }

    var body: some View {
        HStack(spacing: 2) {
            Image(systemName: totalUnread > 0 ? "tray.full.fill" : "tray.fill")
            if totalUnread > 0 {
                Text("\(totalUnread)")
                    .font(.system(size: 10))
            }
        }
    }
}

struct SettingsView: View {
    @AppStorage("refreshInterval") private var refreshInterval = 120.0
    @AppStorage("showEmailPreview") private var showEmailPreview = true
    @AppStorage("maxItemsPerSection") private var maxItemsPerSection = 10

    var body: some View {
        Form {
            Section("General") {
                Picker("Refresh Interval", selection: $refreshInterval) {
                    Text("30 seconds").tag(30.0)
                    Text("1 minute").tag(60.0)
                    Text("2 minutes").tag(120.0)
                    Text("5 minutes").tag(300.0)
                }

                Stepper("Max items per section: \(maxItemsPerSection)",
                        value: $maxItemsPerSection, in: 5...25)
            }

            Section("Mail") {
                Toggle("Show email preview", isOn: $showEmailPreview)
            }

            Section("About") {
                Text("InboxBar v1.0")
                    .foregroundColor(.secondary)
                Text("A menu bar app for your emails, messages, and calendar.")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
        }
        .formStyle(.grouped)
        .frame(width: 400, height: 300)
    }
}
