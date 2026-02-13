import Foundation
import Combine

@MainActor
final class MailService: ObservableObject {
    @Published var emails: [EmailMessage] = []
    @Published var unreadCount: Int = 0

    private var refreshTimer: Timer?

    init() {
        startAutoRefresh()
    }

    /// Fetches recent important emails using the Mail.app scripting bridge.
    /// Falls back to sample data when scripting access is unavailable.
    func fetchRecentEmails() {
        let script = """
        tell application "Mail"
            set recentMessages to {}
            set inboxMessages to messages of inbox
            repeat with i from 1 to (minimum of {count of inboxMessages, 20})
                set msg to item i of inboxMessages
                set msgData to {id of msg, sender of msg, subject of msg, ¬
                    content of msg, date received of msg, read status of msg, ¬
                    flagged status of msg}
                set end of recentMessages to msgData
            end repeat
            return recentMessages
        end tell
        """

        if let appleScript = NSAppleScript(source: script) {
            var error: NSDictionary?
            let result = appleScript.executeAndReturnError(&error)

            if error == nil {
                emails = parseAppleScriptResult(result)
                unreadCount = emails.filter { !$0.isRead }.count
                return
            }
        }

        loadSampleData()
    }

    private func parseAppleScriptResult(_ result: NSAppleEventDescriptor) -> [EmailMessage] {
        var messages: [EmailMessage] = []

        for i in 1...result.numberOfItems {
            guard let item = result.atIndex(i) else { continue }

            let id = item.atIndex(1)?.stringValue ?? UUID().uuidString
            let sender = item.atIndex(2)?.stringValue ?? "Unknown"
            let subject = item.atIndex(3)?.stringValue ?? "No Subject"
            let content = item.atIndex(4)?.stringValue ?? ""
            let date = item.atIndex(5)?.dateValue ?? Date()
            let isRead = item.atIndex(6)?.booleanValue ?? false
            let isFlagged = item.atIndex(7)?.booleanValue ?? false

            let preview = String(content.prefix(120))
            let email = EmailMessage(
                id: id,
                sender: extractName(from: sender),
                senderEmail: sender,
                subject: subject,
                preview: preview,
                date: date,
                isRead: isRead,
                isImportant: isFlagged
            )
            messages.append(email)
        }

        return messages
    }

    private func extractName(from sender: String) -> String {
        if let angleBracket = sender.firstIndex(of: "<") {
            return String(sender[..<angleBracket]).trimmingCharacters(in: .whitespaces)
        }
        return sender
    }

    private func loadSampleData() {
        let now = Date()
        emails = [
            EmailMessage(id: "1", sender: "Alice Johnson", senderEmail: "alice@example.com",
                         subject: "Project Update - Q1 Review", preview: "Hi, here are the latest numbers from our Q1 review...",
                         date: now.addingTimeInterval(-1800), isRead: false, isImportant: true),
            EmailMessage(id: "2", sender: "Bob Smith", senderEmail: "bob@example.com",
                         subject: "Meeting Tomorrow", preview: "Just a reminder about our 10am sync tomorrow...",
                         date: now.addingTimeInterval(-3600), isRead: false, isImportant: false),
            EmailMessage(id: "3", sender: "Carol Davis", senderEmail: "carol@example.com",
                         subject: "Design Review Feedback", preview: "I've reviewed the latest mockups and have some thoughts...",
                         date: now.addingTimeInterval(-7200), isRead: true, isImportant: true),
        ]
        unreadCount = emails.filter { !$0.isRead }.count
    }

    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 120, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.fetchRecentEmails()
            }
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }
}
