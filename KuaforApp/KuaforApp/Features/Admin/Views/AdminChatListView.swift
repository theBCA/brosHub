import SwiftUI

// MARK: - Admin Chat List View
struct AdminChatListView: View {
    @StateObject private var chatService = ChatService.shared
    let branchId: String?
    
    init(branchId: String? = nil) {
        self.branchId = branchId
    }
    
    var body: some View {
        ZStack {
            Color.appBackground
                .ignoresSafeArea()
            
            if chatService.conversations.isEmpty {
                emptyStateView
            } else {
                conversationsList
            }
        }
        .navigationTitle("Mesajlar")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            chatService.startListeningToConversations(branchId: branchId)
        }
        .onDisappear {
            chatService.stopListeningToConversations()
        }
    }
    
    // MARK: - Empty State
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 60))
                .foregroundColor(.appTextTertiary)
            
            Text("Henüz mesaj yok")
                .font(.appBody())
                .foregroundColor(.appTextSecondary)
        }
    }
    
    // MARK: - Conversations List
    private var conversationsList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(chatService.conversations) { conversation in
                    NavigationLink(destination: ChatView(conversationId: conversation.id ?? "", isAdmin: true)) {
                        ConversationRow(conversation: conversation)
                    }
                    
                    Divider()
                        .background(Color.appTextTertiary)
                        .padding(.leading, 72)
                }
            }
        }
    }
}

// MARK: - Conversation Row
struct ConversationRow: View {
    let conversation: Conversation
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack {
                Circle()
                    .fill(Color.appGold.opacity(0.2))
                
                Text(String(conversation.customerName.prefix(1)).uppercased())
                    .font(.appHeadline())
                    .foregroundColor(.appGold)
            }
            .frame(width: 50, height: 50)
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(conversation.customerName)
                        .font(.appBody())
                        .fontWeight(.semibold)
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Text(conversation.formattedLastMessageTime)
                        .font(.system(size: 11))
                        .foregroundColor(.appTextTertiary)
                }
                
                HStack {
                    Text(conversation.lastMessage)
                        .font(.appBody(14))
                        .foregroundColor(.appTextSecondary)
                        .lineLimit(1)
                    
                    Spacer()
                    
                    if conversation.unreadCountAdmin > 0 {
                        Text("\(conversation.unreadCountAdmin)")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.black)
                            .frame(minWidth: 22, minHeight: 22)
                            .background(Color.appGold)
                            .clipShape(Circle())
                    }
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        AdminChatListView()
    }
}

