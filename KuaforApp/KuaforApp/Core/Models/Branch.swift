import Foundation
import FirebaseFirestore
import CoreLocation

// MARK: - Branch Model
struct Branch: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var name: String
    var address: String
    var city: String
    var district: String
    var phone: String
    var email: String?
    var location: GeoPoint
    var imageURL: String?
    var workingHours: [WorkingHour]
    var isActive: Bool
    var createdAt: Date
    
    // Personalization & Rich Profile
    var galleryURLs: [String] = []
    var description: String?
    var socialMediaLinks: [String: String]? // e.g. ["instagram": "url", "website": "url"]
    var websiteURL: String?
    
    // Computed properties
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(
            latitude: location.latitude,
            longitude: location.longitude
        )
    }
    
    var fullAddress: String {
        "\(address), \(district), \(city)"
    }
    
    var formattedPhone: String {
        phone.formattedPhoneNumber
    }
    
    func isOpenNow() -> Bool {
        let calendar = Calendar.current
        let now = Date()
        let weekday = calendar.component(.weekday, from: now)
        
        guard let todayHours = workingHours.first(where: { $0.dayOfWeek == weekday && $0.isOpen }) else {
            return false
        }
        
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        guard let openTime = formatter.date(from: todayHours.openTime),
              let closeTime = formatter.date(from: todayHours.closeTime) else {
            return false
        }
        
        let currentTime = formatter.string(from: now)
        guard let current = formatter.date(from: currentTime) else {
            return false
        }
        
        return current >= openTime && current <= closeTime
    }
    
    func todayWorkingHours() -> String {
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: Date())
        
        guard let todayHours = workingHours.first(where: { $0.dayOfWeek == weekday }) else {
            return "Kapalı"
        }
        
        if !todayHours.isOpen {
            return "Kapalı"
        }
        
        return "\(todayHours.openTime) - \(todayHours.closeTime)"
    }
    
    // MARK: - Working Hour
    struct WorkingHour: Codable, Equatable {
        let dayOfWeek: Int // 1 = Sunday, 7 = Saturday
        let openTime: String // "09:00"
        let closeTime: String // "20:00"
        let isOpen: Bool
        
        var dayName: String {
            let days = ["", "Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"]
            return days[dayOfWeek]
        }
        
        var displayHours: String {
            isOpen ? "\(openTime) - \(closeTime)" : "Kapalı"
        }
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        name: String,
        address: String,
        city: String,
        district: String,
        phone: String,
        email: String? = nil,
        location: GeoPoint,
        imageURL: String? = nil,
        workingHours: [WorkingHour] = [],
        isActive: Bool = true,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.city = city
        self.district = district
        self.phone = phone
        self.email = email
        self.location = location
        self.imageURL = imageURL
        self.workingHours = workingHours
        self.isActive = isActive
        self.createdAt = createdAt
        
        // New fields
        self.galleryURLs = []
        self.description = nil
        self.socialMediaLinks = nil
        self.websiteURL = nil
    }
    
    // Extended Init
    init(
        id: String? = nil,
        name: String,
        address: String,
        city: String,
        district: String,
        phone: String,
        email: String? = nil,
        location: GeoPoint,
        imageURL: String? = nil,
        workingHours: [WorkingHour] = [],
        isActive: Bool = true,
        createdAt: Date = Date(),
        galleryURLs: [String] = [],
        description: String? = nil,
        socialMediaLinks: [String: String]? = nil,
        websiteURL: String? = nil
    ) {
        self.id = id
        self.name = name
        self.address = address
        self.city = city
        self.district = district
        self.phone = phone
        self.email = email
        self.location = location
        self.imageURL = imageURL
        self.workingHours = workingHours
        self.isActive = isActive
        self.createdAt = createdAt
        self.galleryURLs = galleryURLs
        self.description = description
        self.socialMediaLinks = socialMediaLinks
        self.websiteURL = websiteURL
    }
}

// MARK: - Mock Data
extension Branch {
    static let mock = Branch(
        id: "branch1",
        name: "Bro's Hub Kadıköy",
        address: "Bağdat Caddesi No: 123",
        city: "İstanbul",
        district: "Kadıköy",
        phone: "5551234567",
        email: "kadikoy@broshub.com",
        location: GeoPoint(latitude: 40.9833, longitude: 29.0500),
        imageURL: "https://picsum.photos/seed/branch-kadikoy/600/400",
        workingHours: [
            WorkingHour(dayOfWeek: 1, openTime: "10:00", closeTime: "18:00", isOpen: true),
            WorkingHour(dayOfWeek: 2, openTime: "09:00", closeTime: "20:00", isOpen: true),
            WorkingHour(dayOfWeek: 3, openTime: "09:00", closeTime: "20:00", isOpen: true),
            WorkingHour(dayOfWeek: 4, openTime: "09:00", closeTime: "20:00", isOpen: true),
            WorkingHour(dayOfWeek: 5, openTime: "09:00", closeTime: "20:00", isOpen: true),
            WorkingHour(dayOfWeek: 6, openTime: "09:00", closeTime: "20:00", isOpen: true),
            WorkingHour(dayOfWeek: 7, openTime: "09:00", closeTime: "18:00", isOpen: true),
        ],
        isActive: true,
        createdAt: Date(),
        galleryURLs: [
            "https://picsum.photos/seed/salon1/600/400",
            "https://picsum.photos/seed/salon2/600/400",
            "https://picsum.photos/seed/salon3/600/400"
        ],
        description: "İstanbul'un kalbinde, modern ve şık tasarımıyla hizmetinizdeyiz. Profesyonel ekibimizle saç kesimi, boya ve bakım işlemlerinde en son trendleri takip ediyoruz. Konforunuz ve memnuniyetiniz bizim için önceliktir."
    )
    
    static let mockList = [
        mock,
        Branch(
            id: "branch2",
            name: "Bro's Hub Beşiktaş",
            address: "Barbaros Bulvarı No: 45",
            city: "İstanbul",
            district: "Beşiktaş",
            phone: "5559876543",
            location: GeoPoint(latitude: 41.0422, longitude: 29.0067),
            imageURL: "https://picsum.photos/seed/branch-besiktas/600/400",
            workingHours: Branch.mock.workingHours,
            isActive: true,
            createdAt: Date()
        ),
        Branch(
            id: "branch3",
            name: "Bro's Hub Ankara",
            address: "Tunalı Hilmi Caddesi No: 78",
            city: "Ankara",
            district: "Çankaya",
            phone: "5554567890",
            location: GeoPoint(latitude: 39.9208, longitude: 32.8541),
            imageURL: "https://picsum.photos/seed/branch-ankara/600/400",
            workingHours: Branch.mock.workingHours,
            isActive: true,
            createdAt: Date()
        )
    ]
}

