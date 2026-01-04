import Foundation
import FirebaseFirestore

// MARK: - Chat Message Model
struct ChatMessage: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var conversationId: String
    var senderId: String
    var senderName: String
    var senderRole: AppConstants.UserRole
    var message: String
    var imageURL: String?
    var sentAt: Date
    var readAt: Date?
    var isRead: Bool
    
    // Computed properties
    var formattedTime: String {
        if sentAt.isToday {
            return Formatters.timeFormatter.string(from: sentAt)
        } else {
            return Formatters.shortDateFormatter.string(from: sentAt)
        }
    }
    
    var isFromAdmin: Bool {
        senderRole == .admin || senderRole == .staff
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        conversationId: String,
        senderId: String,
        senderName: String,
        senderRole: AppConstants.UserRole,
        message: String,
        imageURL: String? = nil,
        sentAt: Date = Date(),
        readAt: Date? = nil,
        isRead: Bool = false
    ) {
        self.id = id
        self.conversationId = conversationId
        self.senderId = senderId
        self.senderName = senderName
        self.senderRole = senderRole
        self.message = message
        self.imageURL = imageURL
        self.sentAt = sentAt
        self.readAt = readAt
        self.isRead = isRead
    }
}

// MARK: - Conversation Model
struct Conversation: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var customerId: String
    var customerName: String
    var customerPhone: String
    var lastMessage: String
    var lastMessageAt: Date
    var lastMessageSenderId: String
    var unreadCountCustomer: Int
    var unreadCountAdmin: Int
    var createdAt: Date
    var updatedAt: Date
    
    // Computed properties
    var formattedLastMessageTime: String {
        if lastMessageAt.isToday {
            return Formatters.timeFormatter.string(from: lastMessageAt)
        } else if lastMessageAt.isTomorrow {
            return "Dün"
        } else {
            return Formatters.shortDateFormatter.string(from: lastMessageAt)
        }
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        customerId: String,
        customerName: String,
        customerPhone: String,
        lastMessage: String = "",
        lastMessageAt: Date = Date(),
        lastMessageSenderId: String = "",
        unreadCountCustomer: Int = 0,
        unreadCountAdmin: Int = 0,
        createdAt: Date = Date(),
        updatedAt: Date = Date()
    ) {
        self.id = id
        self.customerId = customerId
        self.customerName = customerName
        self.customerPhone = customerPhone
        self.lastMessage = lastMessage
        self.lastMessageAt = lastMessageAt
        self.lastMessageSenderId = lastMessageSenderId
        self.unreadCountCustomer = unreadCountCustomer
        self.unreadCountAdmin = unreadCountAdmin
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

// MARK: - Mock Data
extension ChatMessage {
    static let mock = ChatMessage(
        id: "msg1",
        conversationId: "conv1",
        senderId: "user123",
        senderName: "Ahmet Yılmaz",
        senderRole: .customer,
        message: "Merhaba, yarın için randevu alabilir miyim?",
        sentAt: Date().adding(hours: -2)
    )
    
    static let mockList: [ChatMessage] = [
        mock,
        ChatMessage(
            id: "msg2",
            conversationId: "conv1",
            senderId: "admin123",
            senderName: "Salon",
            senderRole: .admin,
            message: "Merhaba! Tabii ki, hangi saati tercih edersiniz?",
            sentAt: Date().adding(hours: -1),
            isRead: true
        ),
        ChatMessage(
            id: "msg3",
            conversationId: "conv1",
            senderId: "user123",
            senderName: "Ahmet Yılmaz",
            senderRole: .customer,
            message: "14:00 uygun olur mu?",
            sentAt: Date().adding(minutes: -30)
        ),
        ChatMessage(
            id: "msg4",
            conversationId: "conv1",
            senderId: "admin123",
            senderName: "Salon",
            senderRole: .admin,
            message: "Evet, 14:00 müsait. Randevunuzu oluşturduk. Görüşmek üzere!",
            sentAt: Date().adding(minutes: -15),
            isRead: true
        )
    ]
}

extension Conversation {
    static let mock = Conversation(
        id: "conv1",
        customerId: "user123",
        customerName: "Ahmet Yılmaz",
        customerPhone: "5551234567",
        lastMessage: "Evet, 14:00 müsait. Randevunuzu oluşturduk.",
        lastMessageAt: Date().adding(minutes: -15),
        lastMessageSenderId: "admin123",
        unreadCountCustomer: 0,
        unreadCountAdmin: 1,
        createdAt: Date().adding(days: -7),
        updatedAt: Date().adding(minutes: -15)
    )
    
    static let mockList: [Conversation] = [
        mock,
        Conversation(
            id: "conv2",
            customerId: "user456",
            customerName: "Ayşe Demir",
            customerPhone: "5559876543",
            lastMessage: "Teşekkür ederim!",
            lastMessageAt: Date().adding(hours: -3),
            lastMessageSenderId: "user456",
            unreadCountCustomer: 0,
            unreadCountAdmin: 0,
            createdAt: Date().adding(days: -14),
            updatedAt: Date().adding(hours: -3)
        )
    ]
}

