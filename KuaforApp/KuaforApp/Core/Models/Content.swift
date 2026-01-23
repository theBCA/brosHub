import Foundation
import FirebaseFirestore
import SwiftUI

// MARK: - Content Model (Articles, Videos, Gallery)
struct Content: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var type: AppConstants.ContentType
    var title: String
    var body: String
    var summary: String?
    var imageURL: String?
    var videoURL: String?
    var thumbnailURL: String?
    var category: String?
    var tags: [String]
    var authorName: String?
    var isPublished: Bool
    var isFeatured: Bool
    var publishedAt: Date?
    var createdAt: Date
    var updatedAt: Date?
    var viewCount: Int
    
    // Computed properties
    var formattedDate: String {
        guard let date = publishedAt else { return "" }
        return Formatters.dateFormatter.string(from: date)
    }
    
    var shortSummary: String {
        if let summary = summary, !summary.isEmpty {
            return summary
        }
        let maxLength = 100
        if body.count > maxLength {
            return String(body.prefix(maxLength)) + "..."
        }
        return body
    }
    
    var displayImageURL: String? {
        imageURL ?? thumbnailURL
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        type: AppConstants.ContentType,
        title: String,
        body: String = "",
        summary: String? = nil,
        imageURL: String? = nil,
        videoURL: String? = nil,
        thumbnailURL: String? = nil,
        category: String? = nil,
        tags: [String] = [],
        authorName: String? = nil,
        isPublished: Bool = true,
        isFeatured: Bool = false,
        publishedAt: Date? = nil,
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        viewCount: Int = 0
    ) {
        self.id = id
        self.type = type
        self.title = title
        self.body = body
        self.summary = summary
        self.imageURL = imageURL
        self.videoURL = videoURL
        self.thumbnailURL = thumbnailURL
        self.category = category
        self.tags = tags
        self.authorName = authorName
        self.isPublished = isPublished
        self.isFeatured = isFeatured
        self.publishedAt = publishedAt ?? createdAt
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.viewCount = viewCount
    }
}

// MARK: - Hair Style Model (Gallery Item)
struct HairStyle: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var name: String
    var description: String?
    var imageURL: String
    var category: String // e.g., "Erkek", "Kadın", "Çocuk"
    var tags: [String]
    var isFeatured: Bool
    var sortOrder: Int
    var branchId: String?
    var createdAt: Date
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        name: String,
        description: String? = nil,
        imageURL: String,
        category: String,
        tags: [String] = [],
        isFeatured: Bool = false,
        sortOrder: Int = 0,
        branchId: String? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.imageURL = imageURL
        self.category = category
        self.tags = tags
        self.isFeatured = isFeatured
        self.sortOrder = sortOrder
        self.branchId = branchId
        self.createdAt = createdAt
    }
}

// MARK: - Announcement Model
struct Announcement: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var title: String
    var message: String
    var type: AnnouncementType
    var imageURL: String?
    var actionURL: String?
    var actionType: ActionType?
    var targetAudience: TargetAudience
    var branchId: String?
    var isActive: Bool
    var startDate: Date
    var endDate: Date?
    var createdAt: Date
    var sentAt: Date?
    
    enum AnnouncementType: String, Codable, CaseIterable {
        case info = "info"
        case promotion = "promotion"
        case event = "event"
        case urgent = "urgent"
        
        var displayName: String {
            switch self {
            case .info: return "Bilgi"
            case .promotion: return "Kampanya"
            case .event: return "Etkinlik"
            case .urgent: return "Acil"
            }
        }
        
        var icon: String {
            switch self {
            case .info: return "info.circle.fill"
            case .promotion: return "tag.fill"
            case .event: return "calendar.badge.clock"
            case .urgent: return "exclamationmark.triangle.fill"
            }
        }
        
        var color: Color {
            switch self {
            case .info: return .blue
            case .promotion: return .appGold
            case .event: return .purple
            case .urgent: return .red
            }
        }
    }
    
    enum ActionType: String, Codable {
        case none = "none"
        case openURL = "open_url"
        case openAppointments = "open_appointments"
        case openChat = "open_chat"
        case openContent = "open_content"
    }
    
    enum TargetAudience: String, Codable {
        case all = "all"
        case customers = "customers"
        case newCustomers = "new_customers"
        case returningCustomers = "returning_customers"
    }
    
    var isCurrentlyActive: Bool {
        guard isActive else { return false }
        let now = Date()
        if now < startDate { return false }
        if let endDate = endDate, now > endDate { return false }
        return true
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        title: String,
        message: String,
        type: AnnouncementType = .info,
        imageURL: String? = nil,
        actionURL: String? = nil,
        actionType: ActionType? = nil,
        targetAudience: TargetAudience = .all,
        branchId: String? = nil,
        isActive: Bool = true,
        startDate: Date = Date(),
        endDate: Date? = nil,
        createdAt: Date = Date(),
        sentAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.type = type
        self.imageURL = imageURL
        self.actionURL = actionURL
        self.actionType = actionType
        self.targetAudience = targetAudience
        self.branchId = branchId
        self.isActive = isActive
        self.startDate = startDate
        self.endDate = endDate
        self.createdAt = createdAt
        self.sentAt = sentAt
    }
}

// MARK: - Mock Data
extension Content {
    static let mockArticle = Content(
        id: "article1",
        type: .article,
        title: "2024 Saç Trendleri",
        body: """
        Bu yıl saç trendlerinde doğallık ön plana çıkıyor. İşte öne çıkan stiller:
        
        1. Doğal Dalgalar
        Doğal görünümlü dalgalı saçlar bu sezon çok popüler.
        
        2. Kısa Kesimler
        Pixie ve bob kesimler yeniden trend.
        
        3. Retro Stiller
        70'ler ve 80'lerden ilham alan stiller geri dönüyor.
        """,
        summary: "2024 yılının en trend saç modelleri ve stilleri",
        category: "Trendler",
        tags: ["trend", "2024", "saç modelleri"],
        authorName: "Bro's Hub Ekibi",
        isFeatured: true,
        publishedAt: Date().adding(days: -5),
        viewCount: 1250
    )
    
    static let mockVideo = Content(
        id: "video1",
        type: .video,
        title: "Evde Saç Bakımı İpuçları",
        body: "Evde saç bakımı için profesyonel öneriler",
        videoURL: "https://youtube.com/watch?v=example",
        thumbnailURL: "https://picsum.photos/seed/video-thumb/400/225",
        category: "Bakım",
        tags: ["bakım", "ipuçları", "evde bakım"],
        publishedAt: Date().adding(days: -10),
        viewCount: 3500
    )
    
    static let mockList: [Content] = [
        mockArticle,
        mockVideo,
        Content(
            id: "article2",
            type: .article,
            title: "Saç Boyama Rehberi",
            body: "Saç boyatmadan önce bilmeniz gerekenler...",
            summary: "Profesyonel saç boyama ipuçları",
            category: "Bakım",
            tags: ["boyama", "renk", "bakım"],
            publishedAt: Date().adding(days: -15),
            viewCount: 890
        )
    ]
}

extension HairStyle {
    static let mock = HairStyle(
        id: "style1",
        name: "Modern Fade",
        description: "Yanlar kısa, üst uzun modern kesim",
        imageURL: "https://picsum.photos/seed/fade1/400/500",
        category: "Erkek",
        tags: ["fade", "modern", "kısa"],
        isFeatured: true,
        sortOrder: 1
    )
    
    static let mockList: [HairStyle] = [
        mock,
        HairStyle(
            id: "style2",
            name: "Klasik Kesim",
            description: "Zamansız klasik erkek kesimi",
            imageURL: "https://picsum.photos/seed/classic1/400/500",
            category: "Erkek",
            tags: ["klasik", "geleneksel"],
            sortOrder: 2
        ),
        HairStyle(
            id: "style3",
            name: "Textured Crop",
            description: "Üstte doku, yanlarda fade",
            imageURL: "https://picsum.photos/seed/textured1/400/500",
            category: "Erkek",
            tags: ["textured", "crop", "modern"],
            isFeatured: true,
            sortOrder: 3
        ),
        HairStyle(
            id: "style4",
            name: "Undercut",
            description: "Cesur ve şık undercut kesim",
            imageURL: "https://picsum.photos/seed/undercut1/400/500",
            category: "Erkek",
            tags: ["undercut", "bold", "modern"],
            sortOrder: 4
        ),
        HairStyle(
            id: "style5",
            name: "Pompadour",
            description: "Retro ilhamlı pompadour",
            imageURL: "https://picsum.photos/seed/pompadour1/400/500",
            category: "Erkek",
            tags: ["pompadour", "retro", "klasik"],
            sortOrder: 5
        ),
        HairStyle(
            id: "style6",
            name: "Buzz Cut",
            description: "Minimalist kısa kesim",
            imageURL: "https://picsum.photos/seed/buzz1/400/500",
            category: "Erkek",
            tags: ["buzz", "kısa", "minimal"],
            sortOrder: 6
        )
    ]
}

extension Announcement {
    static let mock = Announcement(
        id: "announcement1",
        title: "Yılbaşı Kampanyası! 🎄",
        message: "Tüm hizmetlerde %20 indirim! 31 Aralık'a kadar geçerli.",
        type: .promotion,
        actionType: .openAppointments,
        targetAudience: .all,
        startDate: Date().adding(days: -5),
        endDate: Date().adding(days: 10)
    )
}

