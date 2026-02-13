import Foundation

struct ChatMessage: Identifiable {
    let id: String
    let sender: String
    let body: String
    let date: Date
    let isRead: Bool
    let chatService: ChatService

    enum ChatService: String {
        case iMessage = "iMessage"
        case sms = "SMS"
    }

    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    var senderInitial: String {
        String(sender.prefix(1)).uppercased()
    }
}
