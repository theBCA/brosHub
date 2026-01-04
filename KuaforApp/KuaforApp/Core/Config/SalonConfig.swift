import SwiftUI

// MARK: - Salon Configuration
// This file configures the app for different salon customers
// Change these values to customize the app for each customer

struct SalonConfig {
    
    // MARK: - Salon Identity
    static let salonId = "bros-hub"  // Unique ID in Firebase
    static let salonName = "BRO'S HUB"
    static let salonTagline = "Premium Men's Barbershop"
    
    // MARK: - Contact Info
    static let phone = "+90 555 123 4567"
    static let email = "info@broshub.com"
    static let website = "https://broshub.com"
    static let instagram = "@broshub"
    
    // MARK: - Placeholder Images
    static let logoPlaceholder = "https://picsum.photos/seed/broshub-logo/200/200"
    static let bannerPlaceholder = "https://picsum.photos/seed/broshub-banner/800/400"
    static let storePlaceholder = "https://picsum.photos/seed/broshub-store/600/400"
    
    // Stylist profile placeholders
    static let stylistPlaceholders = [
        "https://picsum.photos/seed/stylist1/300/300",
        "https://picsum.photos/seed/stylist2/300/300",
        "https://picsum.photos/seed/stylist3/300/300"
    ]
    
    // Haircut work placeholders
    static let haircutPlaceholders = [
        "https://picsum.photos/seed/haircut1/400/500",
        "https://picsum.photos/seed/haircut2/400/500",
        "https://picsum.photos/seed/haircut3/400/500",
        "https://picsum.photos/seed/haircut4/400/500",
        "https://picsum.photos/seed/haircut5/400/500",
        "https://picsum.photos/seed/haircut6/400/500"
    ]
    
    // Gallery placeholders
    static let galleryPlaceholders = [
        "https://picsum.photos/seed/gallery1/400/500",
        "https://picsum.photos/seed/gallery2/400/500",
        "https://picsum.photos/seed/gallery3/400/500",
        "https://picsum.photos/seed/gallery4/400/500"
    ]
    
    // MARK: - Theme Colors
    static let primaryColor = Color(hex: "D4AF37")      // Gold
    static let backgroundColor = Color(hex: "0A0A0A")   // Near black
    static let surfaceColor = Color(hex: "1A1A1A")      // Dark surface
    static let textPrimary = Color.white
    static let textSecondary = Color(hex: "9CA3AF")
    
    // MARK: - Typography
    static let titleFont = "Didot-Bold"
    static let bodyFont = "SFProDisplay-Regular"
    
    // MARK: - Features Toggle
    static let enableChat = true
    static let enableOnlineBooking = true
    static let enableGallery = true
    static let enableTeamView = true
    static let enablePushNotifications = true
    
    // MARK: - Firebase Collections (namespaced by salonId)
    static var branchesCollection: String { "salons/\(salonId)/branches" }
    static var servicesCollection: String { "salons/\(salonId)/services" }
    static var stylistsCollection: String { "salons/\(salonId)/stylists" }
    static var appointmentsCollection: String { "salons/\(salonId)/appointments" }
    static var galleryCollection: String { "salons/\(salonId)/gallery" }
    static var announcementsCollection: String { "salons/\(salonId)/announcements" }
    
    // MARK: - Storage Paths
    static var logoPath: String { "salons/\(salonId)/logo.png" }
    static var bannerPath: String { "salons/\(salonId)/banner.png" }
    static func stylistPhotoPath(_ stylistId: String) -> String {
        "salons/\(salonId)/stylists/\(stylistId)/profile.jpg"
    }
    static func stylistWorkPath(_ stylistId: String, _ photoId: String) -> String {
        "salons/\(salonId)/stylists/\(stylistId)/works/\(photoId).jpg"
    }
    static func galleryPath(_ photoId: String) -> String {
        "salons/\(salonId)/gallery/\(photoId).jpg"
    }
}

// MARK: - Color Extension for Hex
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

