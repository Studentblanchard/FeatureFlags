import Foundation

struct EmailMessage: Identifiable {
    let id: String
    let sender: String
    let senderEmail: String
    let subject: String
    let preview: String
    let date: Date
    let isRead: Bool
    let isImportant: Bool

    var formattedDate: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: date, relativeTo: Date())
    }

    var senderInitial: String {
        String(sender.prefix(1)).uppercased()
    }
}
