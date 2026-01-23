import Foundation
import FirebaseFirestore

// MARK: - Chat Service
@MainActor
class ChatService: ObservableObject {
    static let shared = ChatService()
    
    @Published var messages: [ChatMessage] = []
    @Published var conversations: [Conversation] = []
    @Published var unreadCount: Int = 0
    
    private let db = Firestore.firestore()
    private var messagesListener: ListenerRegistration?
    private var conversationsListener: ListenerRegistration?
    private var unreadListener: ListenerRegistration?
    
    private init() {}
    
    // Note: deinit not needed for singleton - it will never be deallocated
    // Listeners are cleaned up via stopListening() when user logs out
    
    // MARK: - Customer Chat Functions
    func startListeningToMessages(conversationId: String) {
        stopListeningToMessages()
        
        messagesListener = db.collection(AppConstants.Collections.chatMessages)
            .whereField("conversationId", isEqualTo: conversationId)
            .order(by: "sentAt", descending: false)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Error fetching messages: \(error?.localizedDescription ?? "Unknown")")
                    return
                }
                
                self?.messages = documents.compactMap { try? $0.data(as: ChatMessage.self) }
            }
    }
    
    func stopListeningToMessages() {
        messagesListener?.remove()
        messagesListener = nil
    }
    
    func sendMessage(
        conversationId: String,
        message: String,
        senderName: String,
        senderRole: AppConstants.UserRole
    ) async throws {
        guard let senderId = AuthService.shared.authState.currentUser?.id else {
            throw ChatError.notAuthenticated
        }
        
        let chatMessage = ChatMessage(
            conversationId: conversationId,
            senderId: senderId,
            senderName: senderName,
            senderRole: senderRole,
            message: message,
            sentAt: Date()
        )
        
        // Add message
        let messageRef = db.collection(AppConstants.Collections.chatMessages).document()
        try messageRef.setData(from: chatMessage)
        
        // Update conversation
        let conversationRef = db.collection(AppConstants.Collections.conversations).document(conversationId)
        
        var updateData: [String: Any] = [
            "lastMessage": message,
            "lastMessageAt": FieldValue.serverTimestamp(),
            "lastMessageSenderId": senderId,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        // Increment unread count for the other party
        if senderRole == .customer {
            updateData["unreadCountAdmin"] = FieldValue.increment(Int64(1))
        } else {
            updateData["unreadCountCustomer"] = FieldValue.increment(Int64(1))
        }
        
        try await conversationRef.updateData(updateData)
    }
    
    func getOrCreateConversation(for user: User) async throws -> String {
        guard let userId = user.id else {
            throw ChatError.notAuthenticated
        }
        
        // Check if conversation exists
        let snapshot = try await db.collection(AppConstants.Collections.conversations)
            .whereField("customerId", isEqualTo: userId)
            .limit(to: 1)
            .getDocuments()
        
        if let existingDoc = snapshot.documents.first {
            return existingDoc.documentID
        }
        
        // Create new conversation
        let conversation = Conversation(
            customerId: userId,
            customerName: user.displayName,
            customerPhone: user.phone
        )
        
        let docRef = db.collection(AppConstants.Collections.conversations).document(userId)
        try docRef.setData(from: conversation)
        
        return userId
    }
    
    func markMessagesAsRead(conversationId: String, isAdmin: Bool) async throws {
        let conversationRef = db.collection(AppConstants.Collections.conversations).document(conversationId)
        
        if isAdmin {
            try await conversationRef.updateData(["unreadCountAdmin": 0])
        } else {
            try await conversationRef.updateData(["unreadCountCustomer": 0])
        }
        
        // Mark individual messages as read
        guard let userId = AuthService.shared.authState.currentUser?.id else { return }
        
        let unreadMessages = try await db.collection(AppConstants.Collections.chatMessages)
            .whereField("conversationId", isEqualTo: conversationId)
            .whereField("isRead", isEqualTo: false)
            .whereField("senderId", isNotEqualTo: userId)
            .getDocuments()
        
        let batch = db.batch()
        for doc in unreadMessages.documents {
            batch.updateData([
                "isRead": true,
                "readAt": FieldValue.serverTimestamp()
            ], forDocument: doc.reference)
        }
        
        try await batch.commit()
    }
    
    // MARK: - Admin Chat Functions
    func startListeningToConversations(branchId: String? = nil) {
        stopListeningToConversations()
        
        let query: Query = {
            var q = db.collection(AppConstants.Collections.conversations)
            if let branchId = branchId {
                return q.whereField("branchId", isEqualTo: branchId)
            }
            return q
        }()
        
        conversationsListener = query
            .order(by: "lastMessageAt", descending: true)
            .addSnapshotListener { [weak self] snapshot, error in
                guard let documents = snapshot?.documents else {
                    print("Error fetching conversations: \(error?.localizedDescription ?? "Unknown")")
                    return
                }
                
                self?.conversations = documents.compactMap { try? $0.data(as: Conversation.self) }
            }
    }
    
    func stopListeningToConversations() {
        conversationsListener?.remove()
        conversationsListener = nil
    }
    
    func startListeningToUnreadCount(isAdmin: Bool, branchId: String? = nil) {
        guard let userId = AuthService.shared.authState.currentUser?.id else { return }
        
        stopListeningToUnreadCount()
        
        if isAdmin {
            // Admin: sum of all unreadCountAdmin (filtered by branch if provided)
            let query: Query = {
                var q = db.collection(AppConstants.Collections.conversations)
                if let branchId = branchId {
                    return q.whereField("branchId", isEqualTo: branchId)
                }
                return q
            }()
            
            unreadListener = query
                .addSnapshotListener { [weak self] snapshot, error in
                    guard let documents = snapshot?.documents else { return }
                    
                    let total = documents.reduce(0) { sum, doc in
                        sum + (doc.data()["unreadCountAdmin"] as? Int ?? 0)
                    }
                    
                    self?.unreadCount = total
                }
        } else {
            // Customer: unreadCountCustomer for their conversation
            unreadListener = db.collection(AppConstants.Collections.conversations)
                .document(userId)
                .addSnapshotListener { [weak self] snapshot, error in
                    guard let data = snapshot?.data() else {
                        self?.unreadCount = 0
                        return
                    }
                    
                    self?.unreadCount = data["unreadCountCustomer"] as? Int ?? 0
                }
        }
    }
    
    func stopListeningToUnreadCount() {
        unreadListener?.remove()
        unreadListener = nil
    }
    
    func stopListening() {
        stopListeningToMessages()
        stopListeningToConversations()
        stopListeningToUnreadCount()
    }
    
    // MARK: - Fetch Functions (non-realtime)
    func fetchRecentMessages(conversationId: String, limit: Int = 50) async throws -> [ChatMessage] {
        let snapshot = try await db.collection(AppConstants.Collections.chatMessages)
            .whereField("conversationId", isEqualTo: conversationId)
            .order(by: "sentAt", descending: true)
            .limit(to: limit)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: ChatMessage.self) }.reversed()
    }
    
    func fetchConversation(id: String) async throws -> Conversation? {
        let doc = try await db.collection(AppConstants.Collections.conversations)
            .document(id)
            .getDocument()
        
        return try? doc.data(as: Conversation.self)
    }
}

// MARK: - Chat Error
enum ChatError: LocalizedError {
    case notAuthenticated
    case conversationNotFound
    case messageFailed
    
    var errorDescription: String? {
        switch self {
        case .notAuthenticated:
            return "Mesaj göndermek için giriş yapmalısınız"
        case .conversationNotFound:
            return "Sohbet bulunamadı"
        case .messageFailed:
            return "Mesaj gönderilemedi"
        }
    }
}

