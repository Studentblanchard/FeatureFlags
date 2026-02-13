import SwiftUI

struct EmailListView: View {
    @ObservedObject var mailService: MailService

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            SectionHeaderView(
                icon: "envelope.fill",
                title: "Mail",
                badge: mailService.unreadCount
            )

            if mailService.emails.isEmpty {
                EmptyStateView(message: "No recent emails")
            } else {
                ForEach(mailService.emails) { email in
                    EmailRowView(email: email)
                    if email.id != mailService.emails.last?.id {
                        Divider().padding(.leading, 44)
                    }
                }
            }
        }
    }
}

struct EmailRowView: View {
    let email: EmailMessage

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(email.isImportant ? Color.orange : Color.blue)
                    .frame(width: 32, height: 32)
                Text(email.senderInitial)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.white)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(email.sender)
                        .font(.system(size: 13, weight: email.isRead ? .regular : .semibold))
                        .lineLimit(1)
                    Spacer()
                    Text(email.formattedDate)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }

                Text(email.subject)
                    .font(.system(size: 12, weight: email.isRead ? .regular : .medium))
                    .lineLimit(1)

                Text(email.preview)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }

            if !email.isRead {
                Circle()
                    .fill(Color.blue)
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .contentShape(Rectangle())
        .onTapGesture {
            openInMail(email)
        }
    }

    private func openInMail(_ email: EmailMessage) {
        if let url = URL(string: "message://\(email.id)") {
            NSWorkspace.shared.open(url)
        }
    }
}
