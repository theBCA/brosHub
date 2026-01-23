import Foundation
import FirebaseFirestore

// MARK: - Service Model
struct Service: Identifiable, Codable, Equatable, Hashable {
    @DocumentID var id: String?
    var name: String
    var description: String
    var category: AppConstants.ServiceCategory
    var durationMinutes: Int
    var priceInCents: Int
    var imageURL: String?
    var branchId: String? // Optional: if nil, it might be a global template or just unassigned
    var isActive: Bool
    var sortOrder: Int
    
    // Computed properties
    var formattedPrice: String {
        Formatters.formatPrice(priceInCents)
    }
    
    var formattedDuration: String {
        Formatters.formatDuration(durationMinutes)
    }
    
    var categoryIcon: String {
        category.icon
    }
    
    var categoryName: String {
        category.displayName
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        name: String,
        description: String = "",
        category: AppConstants.ServiceCategory,
        durationMinutes: Int,
        priceInCents: Int,
        imageURL: String? = nil,
        branchId: String? = nil,
        isActive: Bool = true,
        sortOrder: Int = 0
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.category = category
        self.durationMinutes = durationMinutes
        self.priceInCents = priceInCents
        self.imageURL = imageURL
        self.branchId = branchId
        self.isActive = isActive
        self.sortOrder = sortOrder
    }
}

// MARK: - Mock Data
extension Service {
    static let mock = Service(
        id: "service1",
        name: "Erkek Saç Kesimi",
        description: "Profesyonel erkek saç kesimi hizmeti",
        category: .haircut,
        durationMinutes: 30,
        priceInCents: 25000, // 250 TL
        isActive: true,
        sortOrder: 1
    )
    
    static let mockList: [Service] = [
        mock,
        Service(
            id: "service2",
            name: "Saç Boyama",
            description: "Tek renk saç boyama",
            category: .coloring,
            durationMinutes: 90,
            priceInCents: 75000,
            isActive: true,
            sortOrder: 2
        ),
        Service(
            id: "service3",
            name: "Saç Şekillendirme",
            description: "Fön ve şekillendirme",
            category: .styling,
            durationMinutes: 45,
            priceInCents: 35000,
            isActive: true,
            sortOrder: 3
        ),
        Service(
            id: "service4",
            name: "Keratin Bakım",
            description: "Keratin ile saç bakımı",
            category: .treatment,
            durationMinutes: 120,
            priceInCents: 150000,
            isActive: true,
            sortOrder: 4
        ),
        Service(
            id: "service5",
            name: "Sakal Tıraşı",
            description: "Klasik sakal tıraşı",
            category: .beard,
            durationMinutes: 20,
            priceInCents: 15000,
            isActive: true,
            sortOrder: 5
        ),
        Service(
            id: "service6",
            name: "Sakal Şekillendirme",
            description: "Sakal düzeltme ve şekillendirme",
            category: .beard,
            durationMinutes: 30,
            priceInCents: 20000,
            isActive: true,
            sortOrder: 6
        ),
        Service(
            id: "service7",
            name: "Highlight",
            description: "Röfle yapımı",
            category: .coloring,
            durationMinutes: 120,
            priceInCents: 120000,
            isActive: true,
            sortOrder: 7
        ),
        Service(
            id: "service8",
            name: "Saç Maskesi",
            description: "Besleyici saç maskesi uygulaması",
            category: .treatment,
            durationMinutes: 30,
            priceInCents: 25000,
            isActive: true,
            sortOrder: 8
        )
    ]
    
    // Group services by category
    static func groupedByCategory(_ services: [Service]) -> [(category: AppConstants.ServiceCategory, services: [Service])] {
        let grouped = Dictionary(grouping: services) { $0.category }
        return AppConstants.ServiceCategory.allCases.compactMap { category in
            guard let services = grouped[category], !services.isEmpty else { return nil }
            return (category: category, services: services.sorted { $0.sortOrder < $1.sortOrder })
        }
    }
}

