import SwiftUI

// MARK: - Customer Chat List View (shows their conversation)
struct ChatListView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var chatService = ChatService.shared
    @State private var conversationId: String?
    @State private var isLoadingConversation = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.appBackground
                    .ignoresSafeArea()
                
                if !authViewModel.isAuthenticated {
                    loginRequiredView
                } else if isLoadingConversation {
                    ProgressView()
                        .tint(.appGold)
                } else if let conversationId = conversationId {
                    ChatView(conversationId: conversationId, isAdmin: false)
                } else {
                    startConversationView
                }
            }
            .navigationTitle("Mesajlar")
            .navigationBarTitleDisplayMode(.large)
        }
        .task {
            await loadOrCreateConversation()
        }
    }
    
    // MARK: - Login Required View
    private var loginRequiredView: some View {
        VStack(spacing: 24) {
            Image(systemName: "bubble.left.and.bubble.right.fill")
                .font(.system(size: 60))
                .foregroundColor(.appGold)
            
            Text("Giriş Yapın")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text("Bizimle iletişime geçmek için giriş yapmanız gerekiyor")
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                authViewModel.showLoginSheet()
            }) {
                Text("Giriş Yap")
                    .font(.appBody())
                    .fontWeight(.semibold)
                    .foregroundColor(.black)
                    .padding(.horizontal, 48)
                    .padding(.vertical, 16)
                    .background(Color.appGold)
                    .cornerRadius(25)
            }
        }
        .padding(32)
    }
    
    // MARK: - Start Conversation View
    private var startConversationView: some View {
        VStack(spacing: 24) {
            Image(systemName: "bubble.left.and.bubble.right")
                .font(.system(size: 60))
                .foregroundColor(.appGold)
            
            Text("Bize Ulaşın")
                .font(.appHeadline())
                .foregroundColor(.appTextPrimary)
            
            Text("Sorularınız veya istekleriniz için bize mesaj gönderin")
                .font(.appBody(14))
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
            
            Button(action: {
                Task {
                    await createConversation()
                }
            }) {
                HStack {
                    Image(systemName: "plus.bubble")
                    Text("Sohbet Başlat")
                }
                .font(.appBody())
                .fontWeight(.semibold)
                .foregroundColor(.black)
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(Color.appGold)
                .cornerRadius(25)
            }
        }
        .padding(32)
    }
    
    private func loadOrCreateConversation() async {
        guard let user = authViewModel.currentUser else { return }
        
        isLoadingConversation = true
        
        do {
            conversationId = try await chatService.getOrCreateConversation(for: user)
        } catch {
            print("Error loading conversation: \(error)")
        }
        
        isLoadingConversation = false
    }
    
    private func createConversation() async {
        guard let user = authViewModel.currentUser else { return }
        
        isLoadingConversation = true
        
        do {
            conversationId = try await chatService.getOrCreateConversation(for: user)
        } catch {
            print("Error creating conversation: \(error)")
        }
        
        isLoadingConversation = false
    }
}

// MARK: - Chat View (Actual conversation)
struct ChatView: View {
    let conversationId: String
    let isAdmin: Bool
    
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var chatService = ChatService.shared
    @State private var messageText = ""
    @State private var scrollProxy: ScrollViewProxy?
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            // Messages list
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(chatService.messages) { message in
                            MessageBubble(
                                message: message,
                                isFromCurrentUser: message.senderId == authViewModel.currentUser?.id
                            )
                            .id(message.id)
                        }
                    }
                    .padding(16)
                }
                .onAppear {
                    scrollProxy = proxy
                }
                .onChange(of: chatService.messages.count) { _ in
                    scrollToBottom(proxy: proxy)
                }
            }
            
            // Input bar
            messageInputBar
        }
        .background(Color.appBackground)
        .onAppear {
            chatService.startListeningToMessages(conversationId: conversationId)
            Task {
                try? await chatService.markMessagesAsRead(conversationId: conversationId, isAdmin: isAdmin)
            }
        }
        .onDisappear {
            chatService.stopListeningToMessages()
        }
    }
    
    // MARK: - Message Input Bar
    private var messageInputBar: some View {
        HStack(spacing: 12) {
            TextField("Mesajınızı yazın...", text: $messageText, axis: .vertical)
                .font(.appBody(14))
                .foregroundColor(.appTextPrimary)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.appSurface)
                .cornerRadius(24)
                .lineLimit(1...5)
                .focused($isInputFocused)
            
            Button(action: sendMessage) {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 20))
                    .foregroundColor(messageText.isEmpty ? .appTextTertiary : .appGold)
                    .frame(width: 44, height: 44)
                    .background(Color.appSurface)
                    .cornerRadius(22)
            }
            .disabled(messageText.isEmpty)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.appSurface.opacity(0.5))
    }
    
    private func sendMessage() {
        guard !messageText.isEmpty,
              let user = authViewModel.currentUser else { return }
        
        let text = messageText
        messageText = ""
        
        Task {
            do {
                try await chatService.sendMessage(
                    conversationId: conversationId,
                    message: text,
                    senderName: user.displayName,
                    senderRole: user.role
                )
            } catch {
                print("Error sending message: \(error)")
                messageText = text // Restore text on failure
            }
        }
    }
    
    private func scrollToBottom(proxy: ScrollViewProxy) {
        guard let lastMessage = chatService.messages.last else { return }
        withAnimation {
            proxy.scrollTo(lastMessage.id, anchor: .bottom)
        }
    }
}

// MARK: - Message Bubble
struct MessageBubble: View {
    let message: ChatMessage
    let isFromCurrentUser: Bool
    
    var body: some View {
        HStack {
            if isFromCurrentUser {
                Spacer(minLength: 60)
            }
            
            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 4) {
                // Sender name for admin messages
                if !isFromCurrentUser && message.isFromAdmin {
                    Text("Salon")
                        .font(.system(size: 11))
                        .foregroundColor(.appGold)
                }
                
                // Message bubble
                Text(message.message)
                    .font(.appBody(14))
                    .foregroundColor(isFromCurrentUser ? .black : .appTextPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(isFromCurrentUser ? Color.appGold : Color.appSurface)
                    .cornerRadius(20, corners: isFromCurrentUser ? [.topLeft, .topRight, .bottomLeft] : [.topLeft, .topRight, .bottomRight])
                
                // Time
                Text(message.formattedTime)
                    .font(.system(size: 10))
                    .foregroundColor(.appTextTertiary)
            }
            
            if !isFromCurrentUser {
                Spacer(minLength: 60)
            }
        }
    }
}

// Corner radius extension is in View+Extensions.swift

// MARK: - Preview
#Preview {
    ChatListView()
        .environmentObject(AuthViewModel())
}

