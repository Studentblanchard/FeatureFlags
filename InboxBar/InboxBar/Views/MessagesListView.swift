import SwiftUI

struct MessagesListView: View {
    @ObservedObject var messagesService: MessagesService

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeaderView(
                icon: "message.fill",
                title: "Messages",
                badge: messagesService.unreadCount
            )

            if messagesService.messages.isEmpty {
                EmptyStateView(message: "No recent messages")
            } else {
                ForEach(messagesService.messages) { message in
                    MessageRowView(message: message)
                    if message.id != messagesService.messages.last?.id {
                        Divider().padding(.leading, 44)
                    }
                }
            }
        }
    }
}

struct MessageRowView: View {
    let message: ChatMessage

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(message.chatService == .iMessage ? Color.blue : Color.green)
                    .frame(width: 32, height: 32)
                Text(message.senderInitial)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(message.sender)
                        .font(.system(size: 13, weight: message.isRead ? .regular : .semibold))
                        .lineLimit(1)
                    if message.chatService == .sms {
                        Text("SMS")
                            .font(.system(size: 9, weight: .medium))
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color.green.opacity(0.2))
                            .foregroundColor(.green)
                            .cornerRadius(3)
                    }
                    Spacer()
                    Text(message.formattedDate)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Text(message.body)
                    .font(.system(size: 12))
                    .foregroundColor(message.isRead ? .secondary : .primary)
                    .lineLimit(2)
            }

            if !message.isRead {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            openInMessages()
        }
    }

    private func openInMessages() {
        if let url = URL(string: "imessage://") {
            NSWorkspace.shared.open(url)
        }
    }
}
