import SwiftUI

// MARK: - App Constants
enum AppConstants {
    static let appName = "Bro's Hub"
    static let appVersion = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    
    // Firestore Collection Names
    enum Collections {
        static let users = "users"
        static let branches = "branches"
        static let services = "services"
        static let appointments = "appointments"
        static let chatMessages = "chatMessages"
        static let conversations = "conversations"
        static let content = "content"
        static let announcements = "announcements"
        static let staff = "staff"
    }
    
    // User Roles
    enum UserRole: String, Codable, CaseIterable {
        case customer = "customer"
        case staff = "staff"
        case admin = "admin"
        
        var displayName: String {
            switch self {
            case .customer: return "Müşteri"
            case .staff: return "Personel"
            case .admin: return "Yönetici"
            }
        }
    }
    
    // Appointment Status
    enum AppointmentStatus: String, Codable, CaseIterable {
        case pending = "pending"
        case confirmed = "confirmed"
        case completed = "completed"
        case cancelled = "cancelled"
        case noShow = "no_show"
        
        var displayName: String {
            switch self {
            case .pending: return "Beklemede"
            case .confirmed: return "Onaylandı"
            case .completed: return "Tamamlandı"
            case .cancelled: return "İptal Edildi"
            case .noShow: return "Gelmedi"
            }
        }
        
        var color: Color {
            switch self {
            case .pending: return .orange
            case .confirmed: return .appGold
            case .completed: return .green
            case .cancelled: return .red
            case .noShow: return .gray
            }
        }
    }
    
    // Content Types
    enum ContentType: String, Codable, CaseIterable {
        case article = "article"
        case video = "video"
        case gallery = "gallery"
        case announcement = "announcement"
        
        var displayName: String {
            switch self {
            case .article: return "Makale"
            case .video: return "Video"
            case .gallery: return "Galeri"
            case .announcement: return "Duyuru"
            }
        }
    }
    
    // Service Categories
    enum ServiceCategory: String, Codable, CaseIterable {
        case haircut = "haircut"
        case coloring = "coloring"
        case styling = "styling"
        case treatment = "treatment"
        case beard = "beard"
        case other = "other"
        
        var displayName: String {
            switch self {
            case .haircut: return "Saç Kesimi"
            case .coloring: return "Boyama"
            case .styling: return "Şekillendirme"
            case .treatment: return "Bakım"
            case .beard: return "Sakal"
            case .other: return "Diğer"
            }
        }
        
        var icon: String {
            switch self {
            case .haircut: return "scissors"
            case .coloring: return "paintpalette"
            case .styling: return "wand.and.stars"
            case .treatment: return "leaf"
            case .beard: return "face.smiling"
            case .other: return "sparkles"
            }
        }
    }
}

// MARK: - App Colors
extension Color {
    static let appGold = Color(red: 212/255, green: 175/255, blue: 55/255)
    static let appGoldLight = Color(red: 240/255, green: 220/255, blue: 130/255)
    static let appGoldDark = Color(red: 170/255, green: 140/255, blue: 45/255)
    static let appBackground = Color.black
    static let appSurface = Color(white: 0.1)
    static let appSurfaceSecondary = Color(white: 0.15)
    static let appTextPrimary = Color.white
    static let appTextSecondary = Color(white: 0.7)
    static let appTextTertiary = Color(white: 0.5)
}

// MARK: - App Fonts
extension Font {
    static func appTitle(_ size: CGFloat = 28) -> Font {
        .custom("Didot-Bold", size: size)
    }
    
    static func appHeadline(_ size: CGFloat = 20) -> Font {
        .system(size: size, weight: .semibold)
    }
    
    static func appBody(_ size: CGFloat = 16) -> Font {
        .system(size: size, weight: .regular)
    }
    
    static func appCaption(_ size: CGFloat = 12) -> Font {
        .system(size: size, weight: .medium)
    }
}

// MARK: - Formatters
enum Formatters {
    static let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateStyle = .long
        return formatter
    }()
    
    static let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.timeStyle = .short
        return formatter
    }()
    
    static let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter
    }()
    
    static let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMM"
        return formatter
    }()
    
    static let priceFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.currencyCode = "TRY"
        formatter.currencySymbol = "₺"
        return formatter
    }()
    
    static func formatPrice(_ cents: Int) -> String {
        let amount = Double(cents) / 100.0
        return priceFormatter.string(from: NSNumber(value: amount)) ?? "₺\(amount)"
    }
    
    static func formatDuration(_ minutes: Int) -> String {
        if minutes < 60 {
            return "\(minutes) dk"
        } else {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            if remainingMinutes == 0 {
                return "\(hours) saat"
            }
            return "\(hours) saat \(remainingMinutes) dk"
        }
    }
}

