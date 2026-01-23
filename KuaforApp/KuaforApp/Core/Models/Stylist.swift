import Foundation

// MARK: - Stylist Model
struct Stylist: Identifiable, Codable {
    var id: String?
    let name: String
    let title: String
    var experience: String?
    var bio: String?
    var profileImageURL: String?
    var specialties: [String]
    var workPhotos: [String]
    var branchId: String?
    var isActive: Bool
    var sortOrder: Int
    
    init(
        id: String? = nil,
        name: String,
        title: String,
        experience: String? = nil,
        bio: String? = nil,
        profileImageURL: String? = nil,
        specialties: [String] = [],
        workPhotos: [String] = [],
        branchId: String? = nil,
        isActive: Bool = true,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.title = title
        self.experience = experience
        self.bio = bio
        self.profileImageURL = profileImageURL
        self.specialties = specialties
        self.workPhotos = workPhotos
        self.branchId = branchId
        self.isActive = isActive
        self.sortOrder = sortOrder
    }
}
