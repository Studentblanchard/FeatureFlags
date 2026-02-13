import Foundation
import Combine
import SQLite3

@MainActor
final class MessagesService: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var unreadCount: Int = 0

    private var refreshTimer: Timer?

    init() {
        startAutoRefresh()
    }

    /// Reads recent messages from the Messages.app chat database.
    /// Falls back to sample data if the database is inaccessible.
    func fetchRecentMessages() {
        let dbPath = NSString(string: "~/Library/Messages/chat.db").expandingTildeInPath

        var db: OpaquePointer?
        guard sqlite3_open_flags(dbPath, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK,
              let db = db else {
            loadSampleData()
            return
        }
        defer { sqlite3_close(db) }

        let query = """
        SELECT
            m.guid,
            COALESCE(h.id, 'Unknown') as sender,
            m.text,
            m.date / 1000000000 + 978307200 as unix_date,
            m.is_read,
            m.service
        FROM message m
        LEFT JOIN handle h ON m.handle_id = h.ROWID
        WHERE m.is_from_me = 0
            AND m.text IS NOT NULL
            AND m.text != ''
        ORDER BY m.date DESC
        LIMIT 20
        """

        var statement: OpaquePointer?
        guard sqlite3_prepare_v2(db, query, -1, &statement, nil) == SQLITE_OK,
              let statement = statement else {
            loadSampleData()
            return
        }
        defer { sqlite3_finalize(statement) }

        var fetchedMessages: [ChatMessage] = []

        while sqlite3_step(statement) == SQLITE_ROW {
            let guid = String(cString: sqlite3_column_text(statement, 0))
            let sender = String(cString: sqlite3_column_text(statement, 1))
            let body = String(cString: sqlite3_column_text(statement, 2))
            let unixDate = sqlite3_column_double(statement, 3)
            let isRead = sqlite3_column_int(statement, 4) != 0
            let service = String(cString: sqlite3_column_text(statement, 5))

            let chatService: ChatMessage.ChatService = service.contains("iMessage") ? .iMessage : .sms

            let message = ChatMessage(
                id: guid,
                sender: sender,
                body: body,
                date: Date(timeIntervalSince1970: unixDate),
                isRead: isRead,
                chatService: chatService
            )
            fetchedMessages.append(message)
        }

        if fetchedMessages.isEmpty {
            loadSampleData()
        } else {
            messages = fetchedMessages
            unreadCount = messages.filter { !$0.isRead }.count
        }
    }

    private func loadSampleData() {
        let now = Date()
        messages = [
            ChatMessage(id: "1", sender: "David Park", body: "Hey, are we still on for lunch?",
                        date: now.addingTimeInterval(-900), isRead: false, chatService: .iMessage),
            ChatMessage(id: "2", sender: "Emma Wilson", body: "Check out this link I found!",
                        date: now.addingTimeInterval(-2400), isRead: false, chatService: .iMessage),
            ChatMessage(id: "3", sender: "Frank Lee", body: "Thanks for your help earlier",
                        date: now.addingTimeInterval(-5400), isRead: true, chatService: .sms),
        ]
        unreadCount = messages.filter { !$0.isRead }.count
    }

    private func startAutoRefresh() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.fetchRecentMessages()
            }
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }
}
