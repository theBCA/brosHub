import Foundation
import FirebaseFirestore

// MARK: - User Model
struct User: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var phone: String
    var email: String?
    var name: String
    var role: AppConstants.UserRole
    var fcmToken: String?
    var profileImageURL: String?
    var createdAt: Date
    var lastLoginAt: Date?
    var branchId: String? // For staff members
    
    // Computed property for display
    var displayName: String {
        if !name.isEmpty {
            return name
        } else if !phone.isEmpty {
            return phone.formattedPhoneNumber
        } else if let email = email, !email.isEmpty {
            return email
        }
        return "Kullanıcı"
    }
    
    var isAdmin: Bool {
        role == .admin
    }
    
    var isStaff: Bool {
        role == .staff || role == .admin
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        phone: String = "",
        email: String? = nil,
        name: String = "",
        role: AppConstants.UserRole = .customer,
        fcmToken: String? = nil,
        profileImageURL: String? = nil,
        createdAt: Date = Date(),
        lastLoginAt: Date? = nil,
        branchId: String? = nil
    ) {
        self.id = id
        self.phone = phone
        self.email = email
        self.name = name
        self.role = role
        self.fcmToken = fcmToken
        self.profileImageURL = profileImageURL
        self.createdAt = createdAt
        self.lastLoginAt = lastLoginAt
        self.branchId = branchId
    }
    
    // MARK: - Codable
    enum CodingKeys: String, CodingKey {
        case id
        case phone
        case email
        case name
        case role
        case fcmToken
        case profileImageURL
        case createdAt
        case lastLoginAt
        case branchId
    }
}

// MARK: - Staff Model (extends User for staff-specific info)
struct Staff: Identifiable, Codable {
    @DocumentID var id: String?
    let userId: String
    var name: String
    var title: String // e.g., "Senior Stylist"
    var branchId: String
    var serviceIds: [String] // Services they can perform
    var profileImageURL: String?
    var bio: String?
    var isActive: Bool
    var workingHours: [WorkingDay]
    
    struct WorkingDay: Codable, Equatable {
        let dayOfWeek: Int // 1 = Sunday, 2 = Monday, etc.
        let startTime: String // "09:00"
        let endTime: String // "18:00"
        let isWorking: Bool
        
        var dayName: String {
            let days = ["", "Pazar", "Pazartesi", "Salı", "Çarşamba", "Perşembe", "Cuma", "Cumartesi"]
            return days[dayOfWeek]
        }
    }
}

// MARK: - Mock Data
extension User {
    static let mock = User(
        id: "user123",
        phone: "5551234567",
        name: "Ahmet Yılmaz",
        role: .customer,
        createdAt: Date()
    )
    
    static let mockAdmin = User(
        id: "admin123",
        phone: "5559876543",
        name: "Admin Kullanıcı",
        role: .admin,
        createdAt: Date()
    )
}

extension Staff {
    static let mock = Staff(
        id: "staff123",
        userId: "user456",
        name: "Mehmet Demir",
        title: "Kıdemli Stilist",
        branchId: "branch1",
        serviceIds: ["service1", "service2"],
        profileImageURL: nil,
        bio: "10 yıllık deneyim",
        isActive: true,
        workingHours: [
            WorkingDay(dayOfWeek: 2, startTime: "09:00", endTime: "18:00", isWorking: true),
            WorkingDay(dayOfWeek: 3, startTime: "09:00", endTime: "18:00", isWorking: true),
            WorkingDay(dayOfWeek: 4, startTime: "09:00", endTime: "18:00", isWorking: true),
            WorkingDay(dayOfWeek: 5, startTime: "09:00", endTime: "18:00", isWorking: true),
            WorkingDay(dayOfWeek: 6, startTime: "09:00", endTime: "18:00", isWorking: true),
            WorkingDay(dayOfWeek: 7, startTime: "10:00", endTime: "16:00", isWorking: true),
        ]
    )
}

