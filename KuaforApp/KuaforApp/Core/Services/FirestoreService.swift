import Foundation
import FirebaseFirestore

// MARK: - Firestore Service Protocol
protocol FirestoreServiceProtocol {
    func fetchUser(_ uid: String) async throws -> User?
    func fetchBranch(id: String) async throws -> Branch?
    func fetchAllBranches() async throws -> [Branch]
    func fetchBranches() async throws -> [Branch]
    func fetchAppointments(forBranch branchId: String, date: Date) async throws -> [Appointment]
    func fetchAppointments(forStaff staffId: String, date: Date) async throws -> [Appointment]
    func fetchAppointments(forCustomer customerId: String) async throws -> [Appointment]
    func fetchUpcomingAppointments(forCustomer customerId: String) async throws -> [Appointment]
    func fetchAllAppointments(forDate date: Date) async throws -> [Appointment]
    func updateAppointmentStatus(appointmentId: String, status: AppConstants.AppointmentStatus, cancelReason: String?) async throws
    func fetchAllCustomers(limit: Int) async throws -> [User]
    func fetchCustomers(forBranch branchId: String) async throws -> [User]
    func searchCustomers(query: String) async throws -> [User]
    func fetchStylists() async throws -> [Stylist]
    func fetchStylists(forBranch branchId: String) async throws -> [Stylist]
    func createStylist(_ stylist: Stylist) async throws -> String
    func updateStylist(_ stylist: Stylist) async throws
    func deleteStylist(id: String) async throws
    func fetchServices(forBranch branchId: String) async throws -> [Service]
    func fetchServices() async throws -> [Service]
    func fetchAllServices() async throws -> [Service]
    func searchServices(query: String) async throws -> [Service]
    func searchBranches(query: String) async throws -> [Branch]
    func fetchAvailableTimeSlots(branchId: String, staffId: String?, date: Date, duration: Int) async throws -> [TimeSlot]
    func createAppointment(_ appointment: Appointment) async throws -> String
    func createBranch(_ branch: Branch) async throws
    func updateBranch(_ branch: Branch) async throws
    func deleteBranch(id: String) async throws
    func fetchArticles(limit: Int) async throws -> [Content]
    func fetchVideos(limit: Int) async throws -> [Content]
    func incrementContentViewCount(contentId: String) async throws
    func fetchFeaturedHairStyles() async throws -> [HairStyle]
    func fetchActiveAnnouncements() async throws -> [Announcement]
    func createContent(_ content: Content) async throws -> String
    func seedInitialDataIfNeeded() async
    func rescheduleAppointment(appointmentId: String, newDateTime: Date, newEndTime: Date) async throws
    func fetchHairStyles(category: String?, limit: Int) async throws -> [HairStyle]
    func createService(_ service: Service) async throws
    func updateService(_ service: Service) async throws
    func deleteService(id: String) async throws
}

// MARK: - Firestore Service
@MainActor
class FirestoreService: FirestoreServiceProtocol {
    static let shared: FirestoreServiceProtocol = FirestoreService()
    
    private let db = Firestore.firestore()
    
    private init() {
        // Enable offline persistence
        let settings = FirestoreSettings()
        settings.cacheSettings = PersistentCacheSettings()
        db.settings = settings
    }
    
    // MARK: - Branches
    func fetchBranches() async throws -> [Branch] {
        let snapshot = try await db.collection(AppConstants.Collections.branches)
            .whereField("isActive", isEqualTo: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Branch.self) }
    }
    
    func fetchAllBranches() async throws -> [Branch] {
        let snapshot = try await db.collection(AppConstants.Collections.branches)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Branch.self) }
    }
    
    func fetchBranch(id: String) async throws -> Branch? {
        let document = try await db.collection(AppConstants.Collections.branches)
            .document(id)
            .getDocument()
        
        return try? document.data(as: Branch.self)
    }
    
    func createBranch(_ branch: Branch) async throws {
        let docRef = db.collection(AppConstants.Collections.branches).document()
        var newBranch = branch
        newBranch.id = docRef.documentID
        try docRef.setData(from: newBranch)
    }
    
    func updateBranch(_ branch: Branch) async throws {
        guard let id = branch.id else { return }
        try db.collection(AppConstants.Collections.branches).document(id).setData(from: branch)
    }
    
    func deleteBranch(id: String) async throws {
        try await db.collection(AppConstants.Collections.branches).document(id).delete()
    }
    
    // MARK: - Services
    func fetchServices() async throws -> [Service] {
        let snapshot = try await db.collection(AppConstants.Collections.services)
            .whereField("isActive", isEqualTo: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Service.self) }.sorted { $0.sortOrder < $1.sortOrder }
    }
    
    func fetchAllServices() async throws -> [Service] {
        let snapshot = try await db.collection(AppConstants.Collections.services)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Service.self) }.sorted { $0.sortOrder < $1.sortOrder }
    }
    
    func fetchServices(byCategory category: AppConstants.ServiceCategory) async throws -> [Service] {
        let snapshot = try await db.collection(AppConstants.Collections.services)
            .whereField("isActive", isEqualTo: true)
            .whereField("category", isEqualTo: category.rawValue)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Service.self) }.sorted { $0.sortOrder < $1.sortOrder }
    }
    
    func fetchServices(forBranch branchId: String) async throws -> [Service] {
        let snapshot = try await db.collection(AppConstants.Collections.services)
            .whereField("branchId", isEqualTo: branchId)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Service.self) }.sorted { $0.sortOrder < $1.sortOrder }
    }
    
    func createService(_ service: Service) async throws {
        let docRef = db.collection(AppConstants.Collections.services).document()
        var newService = service
        newService.id = docRef.documentID
        try docRef.setData(from: newService)
    }
    
    func updateService(_ service: Service) async throws {
        guard let id = service.id else { return }
        try db.collection(AppConstants.Collections.services).document(id).setData(from: service)
    }
    
    func deleteService(id: String) async throws {
        try await db.collection(AppConstants.Collections.services).document(id).delete()
    }
    
    // MARK: - Staff
    func fetchStaff(branchId: String) async throws -> [Stylist] {
        let snapshot = try await db.collection(AppConstants.Collections.staff)
            .whereField("branchId", isEqualTo: branchId)
            .whereField("isActive", isEqualTo: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Stylist.self) }
    }
    
    // MARK: - Appointments
    func createAppointment(_ appointment: Appointment) async throws -> String {
        let docRef = db.collection(AppConstants.Collections.appointments).document()
        var newAppointment = appointment
        newAppointment.id = docRef.documentID
        
        try docRef.setData(from: newAppointment)
        return docRef.documentID
    }
    
    func fetchAppointments(forCustomer customerId: String) async throws -> [Appointment] {
        let snapshot = try await db.collection(AppConstants.Collections.appointments)
            .whereField("customerId", isEqualTo: customerId)
            .order(by: "dateTime", descending: true)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Appointment.self) }
    }
    
    func fetchUpcomingAppointments(forCustomer customerId: String) async throws -> [Appointment] {
        let now = Date()
        let snapshot = try await db.collection(AppConstants.Collections.appointments)
            .whereField("customerId", isEqualTo: customerId)
            .whereField("dateTime", isGreaterThan: Timestamp(date: now))
            .whereField("status", in: ["pending", "confirmed"])
            .order(by: "dateTime")
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Appointment.self) }
    }
    
    func fetchAppointments(forBranch branchId: String, date: Date) async throws -> [Appointment] {
        let startOfDay = date.startOfDay
        let endOfDay = date.endOfDay
        
        let snapshot = try await db.collection(AppConstants.Collections.appointments)
            .whereField("branchId", isEqualTo: branchId)
            .whereField("dateTime", isGreaterThanOrEqualTo: Timestamp(date: startOfDay))
            .whereField("dateTime", isLessThanOrEqualTo: Timestamp(date: endOfDay))
            .order(by: "dateTime")
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Appointment.self) }
    }
    
    func fetchAppointments(forStaff staffId: String, date: Date) async throws -> [Appointment] {
        let startOfDay = date.startOfDay
        let endOfDay = date.endOfDay
        
        // Note: This requires a composite index on [staffId, dateTime]
        let snapshot = try await db.collection(AppConstants.Collections.appointments)
            .whereField("staffId", isEqualTo: staffId)
            .whereField("dateTime", isGreaterThanOrEqualTo: Timestamp(date: startOfDay))
            .whereField("dateTime", isLessThanOrEqualTo: Timestamp(date: endOfDay))
            .order(by: "dateTime")
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Appointment.self) }
    }
    
    func fetchAllAppointments(forDate date: Date) async throws -> [Appointment] {
        let startOfDay = date.startOfDay
        let endOfDay = date.endOfDay
        
        let snapshot = try await db.collection(AppConstants.Collections.appointments)
            .whereField("dateTime", isGreaterThanOrEqualTo: Timestamp(date: startOfDay))
            .whereField("dateTime", isLessThanOrEqualTo: Timestamp(date: endOfDay))
            .order(by: "dateTime")
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Appointment.self) }
    }
    
    func updateAppointmentStatus(appointmentId: String, status: AppConstants.AppointmentStatus, cancelReason: String? = nil) async throws {
        var data: [String: Any] = [
            "status": status.rawValue,
            "updatedAt": FieldValue.serverTimestamp()
        ]
        
        if status == .cancelled {
            data["cancelledAt"] = FieldValue.serverTimestamp()
            if let reason = cancelReason {
                data["cancelReason"] = reason
            }
        }
        
        try await db.collection(AppConstants.Collections.appointments)
            .document(appointmentId)
            .updateData(data)
    }
    
    func rescheduleAppointment(appointmentId: String, newDateTime: Date, newEndTime: Date) async throws {
        try await db.collection(AppConstants.Collections.appointments)
            .document(appointmentId)
            .updateData([
                "dateTime": Timestamp(date: newDateTime),
                "endTime": Timestamp(date: newEndTime),
                "updatedAt": FieldValue.serverTimestamp()
            ])
    }
    
    // MARK: - Available Time Slots
    func fetchAvailableTimeSlots(branchId: String, staffId: String? = nil, date: Date, duration: Int) async throws -> [TimeSlot] {
        // Get branch working hours
        guard let branch = try await fetchBranch(id: branchId) else {
            return []
        }
        
        let calendar = Calendar.current
        let weekday = calendar.component(.weekday, from: date)
        
        guard let workingHours = branch.workingHours.first(where: { $0.dayOfWeek == weekday && $0.isOpen }) else {
            return [] // Branch is closed
        }
        
        // Get existing appointments for the date
        var existingAppointments: [Appointment] = []
        do {
            if let staffId = staffId {
                // If staff is selected, check only their appointments
                existingAppointments = try await fetchAppointments(forStaff: staffId, date: date)
            } else {
                // If checking general branch availability
                existingAppointments = try await fetchAppointments(forBranch: branchId, date: date)
            }
        } catch {
            print("⚠️ Permission or network error fetching appointments for availability: \(error.localizedDescription)")
            // Fallback: Continue without collision detection if restricted, but log it.
        }
        
        // Generate time slots
        var slots: [TimeSlot] = []
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        guard let openTime = formatter.date(from: workingHours.openTime),
              let closeTime = formatter.date(from: workingHours.closeTime) else {
            return []
        }
        
        // Create base date with the target date
        let baseDate = calendar.startOfDay(for: date)
        let openComponents = calendar.dateComponents([.hour, .minute], from: openTime)
        let closeComponents = calendar.dateComponents([.hour, .minute], from: closeTime)
        
        guard let startTime = calendar.date(bySettingHour: openComponents.hour ?? 9, minute: openComponents.minute ?? 0, second: 0, of: baseDate),
              let endTime = calendar.date(bySettingHour: closeComponents.hour ?? 18, minute: closeComponents.minute ?? 0, second: 0, of: baseDate) else {
            return []
        }
        
        var currentSlot = startTime
        let slotInterval = 30 // 30-minute intervals
        
        while currentSlot.adding(minutes: duration) <= endTime {
            let slotEnd = currentSlot.adding(minutes: duration)
            
            // Check if slot conflicts with existing appointments
            // If specific staff is selected, strict collision check.
            // If general branch check, simple collision check (this assumes 1-at-a-time for MVP)
            let isAvailable = !existingAppointments.contains { appointment in
                let appointmentStart = appointment.dateTime
                let appointmentEnd = appointment.endTime
                
                // Check for overlap
                return (currentSlot < appointmentEnd && slotEnd > appointmentStart)
            }
            
            // Don't show past time slots
            let isPast = currentSlot < Date()
            
            slots.append(TimeSlot(time: currentSlot, isAvailable: isAvailable && !isPast))
            currentSlot = currentSlot.adding(minutes: slotInterval)
        }
        
        return slots
    }
    
    // MARK: - Content
    func fetchArticles(limit: Int = 20) async throws -> [Content] {
        let snapshot = try await db.collection(AppConstants.Collections.content)
            .whereField("type", isEqualTo: AppConstants.ContentType.article.rawValue)
            .whereField("isPublished", isEqualTo: true)
            .order(by: "publishedAt", descending: true)
            .limit(to: limit)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Content.self) }
    }
    
    func fetchVideos(limit: Int = 20) async throws -> [Content] {
        let snapshot = try await db.collection(AppConstants.Collections.content)
            .whereField("type", isEqualTo: AppConstants.ContentType.video.rawValue)
            .whereField("isPublished", isEqualTo: true)
            .order(by: "publishedAt", descending: true)
            .limit(to: limit)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: Content.self) }
    }
    
    func fetchContent(id: String) async throws -> Content? {
        let document = try await db.collection(AppConstants.Collections.content)
            .document(id)
            .getDocument()
        
        return try? document.data(as: Content.self)
    }
    
    func incrementContentViewCount(contentId: String) async throws {
        try await db.collection(AppConstants.Collections.content)
            .document(contentId)
            .updateData([
                "viewCount": FieldValue.increment(Int64(1))
            ])
    }
    
    // MARK: - Hair Styles Gallery
    func fetchHairStyles(category: String? = nil, limit: Int = 50) async throws -> [HairStyle] {
        var query: Query = db.collection("hairStyles")
        
        if let category = category {
            query = query.whereField("category", isEqualTo: category)
        }
        
        let snapshot = try await query
            .order(by: "sortOrder")
            .limit(to: limit)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: HairStyle.self) }
    }
    
    func fetchFeaturedHairStyles() async throws -> [HairStyle] {
        let snapshot = try await db.collection("hairStyles")
            .whereField("isFeatured", isEqualTo: true)
            .order(by: "sortOrder")
            .limit(to: 10)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: HairStyle.self) }
    }
    
    // MARK: - Announcements
    func fetchActiveAnnouncements() async throws -> [Announcement] {
        let now = Timestamp(date: Date())
        
        let snapshot = try await db.collection(AppConstants.Collections.announcements)
            .whereField("isActive", isEqualTo: true)
            .whereField("startDate", isLessThanOrEqualTo: now)
            .order(by: "startDate", descending: true)
            .getDocuments()
        
        return snapshot.documents
            .compactMap { try? $0.data(as: Announcement.self) }
            .filter { $0.isCurrentlyActive }
    }
    
    // MARK: - Admin Functions
    func createContent(_ content: Content) async throws -> String {
        let docRef = db.collection(AppConstants.Collections.content).document()
        var newContent = content
        newContent.id = docRef.documentID
        
        try docRef.setData(from: newContent)
        return docRef.documentID
    }
    
    func updateContent(_ content: Content) async throws {
        guard let contentId = content.id else { return }
        
        try db.collection(AppConstants.Collections.content)
            .document(contentId)
            .setData(from: content)
    }
    
    func deleteContent(contentId: String) async throws {
        try await db.collection(AppConstants.Collections.content)
            .document(contentId)
            .delete()
    }
    
    func createAnnouncement(_ announcement: Announcement) async throws -> String {
        let docRef = db.collection(AppConstants.Collections.announcements).document()
        var newAnnouncement = announcement
        newAnnouncement.id = docRef.documentID
        
        try docRef.setData(from: newAnnouncement)
        return docRef.documentID
    }
    
    // MARK: - User (Generic)
    func fetchUser(_ id: String) async throws -> User? {
        let document = try await db.collection(AppConstants.Collections.users)
            .document(id)
            .getDocument()
        
        return try? document.data(as: User.self)
    }

    // MARK: - Customers (Admin)
    func fetchAllCustomers(limit: Int = 100) async throws -> [User] {
        let snapshot = try await db.collection(AppConstants.Collections.users)
            .whereField("role", isEqualTo: AppConstants.UserRole.customer.rawValue)
            .order(by: "createdAt", descending: true)
            .limit(to: limit)
            .getDocuments()
        
        return snapshot.documents.compactMap { try? $0.data(as: User.self) }
    }
    
    func fetchCustomers(forBranch branchId: String) async throws -> [User] {
        // To find customers for a branch, we look at appointments for that branch
        let snapshot = try await db.collection(AppConstants.Collections.appointments)
            .whereField("branchId", isEqualTo: branchId)
            .getDocuments()
        
        let customerIds = Set(snapshot.documents.compactMap { $0.data()["customerId"] as? String })
        
        if customerIds.isEmpty { return [] }
        
        // Firestore 'in' query is limited to 10 items, but for now we'll fetch them individually or in chunks
        // for simplicity in this MVP
        var customers: [User] = []
        for customerId in customerIds {
            if let user = try? await fetchUser(customerId) {
                customers.append(user)
            }
        }
        
        return customers.sorted { $0.createdAt > $1.createdAt }
    }
    
    func searchCustomers(query: String) async throws -> [User] {
        // Note: Firestore doesn't support full-text search
        // For production, consider using Algolia or similar
        let snapshot = try await db.collection(AppConstants.Collections.users)
            .whereField("role", isEqualTo: AppConstants.UserRole.customer.rawValue)
            .getDocuments()
        
        let users = snapshot.documents.compactMap { try? $0.data(as: User.self) }
        
        let lowercasedQuery = query.lowercased()
        return users.filter { user in
            user.name.lowercased().contains(lowercasedQuery) ||
            user.phone.contains(query)
        }
    }
    
    // MARK: - Seed Data (for initial setup)
    func seedInitialDataIfNeeded() async {
        do {
            // Check if branches exist
            let branchSnapshot = try await db.collection(AppConstants.Collections.branches).limit(to: 1).getDocuments()
            if branchSnapshot.documents.isEmpty {
                await seedBranches()
            }
            
            // Check if services exist
            let serviceSnapshot = try await db.collection(AppConstants.Collections.services).limit(to: 1).getDocuments()
            if serviceSnapshot.documents.isEmpty {
                await seedServices()
            }
            
            // Check if stylists exist
            let stylistSnapshot = try await db.collection("stylists").limit(to: 1).getDocuments()
            if stylistSnapshot.documents.isEmpty {
                await seedStylists()
            }
        } catch {
            print("Error checking seed data: \(error)")
        }
    }
    
    private func seedBranches() async {
        let defaultWorkingHours = [
            Branch.WorkingHour(dayOfWeek: 1, openTime: "10:00", closeTime: "18:00", isOpen: true),  // Sunday
            Branch.WorkingHour(dayOfWeek: 2, openTime: "09:00", closeTime: "21:00", isOpen: true),  // Monday
            Branch.WorkingHour(dayOfWeek: 3, openTime: "09:00", closeTime: "21:00", isOpen: true),  // Tuesday
            Branch.WorkingHour(dayOfWeek: 4, openTime: "09:00", closeTime: "21:00", isOpen: true),  // Wednesday
            Branch.WorkingHour(dayOfWeek: 5, openTime: "09:00", closeTime: "21:00", isOpen: true),  // Thursday
            Branch.WorkingHour(dayOfWeek: 6, openTime: "09:00", closeTime: "21:00", isOpen: true),  // Friday
            Branch.WorkingHour(dayOfWeek: 7, openTime: "10:00", closeTime: "20:00", isOpen: true)   // Saturday
        ]
        
        let branches = [
            Branch(
                id: nil,
                name: "Bro's Hub Kadıköy",
                address: "Caferağa Mah. Moda Cad. No:15",
                city: "İstanbul",
                district: "Kadıköy",
                phone: "+90 216 345 67 89",
                location: GeoPoint(latitude: 40.9891, longitude: 29.0258),
                imageURL: "https://picsum.photos/seed/branch-kadikoy/600/400",
                workingHours: defaultWorkingHours,
                isActive: true
            ),
            Branch(
                id: nil,
                name: "Bro's Hub Beşiktaş",
                address: "Sinanpaşa Mah. Beşiktaş Cad. No:42",
                city: "İstanbul",
                district: "Beşiktaş",
                phone: "+90 212 234 56 78",
                location: GeoPoint(latitude: 41.0422, longitude: 29.0075),
                imageURL: "https://picsum.photos/seed/branch-besiktas/600/400",
                workingHours: defaultWorkingHours,
                isActive: true
            )
        ]
        
        for branch in branches {
            do {
                let docRef = db.collection(AppConstants.Collections.branches).document()
                var newBranch = branch
                newBranch.id = docRef.documentID
                try docRef.setData(from: newBranch)
            } catch {
                print("Error seeding branch: \(error)")
            }
        }
    }
    
    private func seedServices() async {
        let services = [
            Service(id: nil, name: "Erkek Saç Kesimi", category: .haircut, durationMinutes: 30, priceInCents: 25000, isActive: true, sortOrder: 1),
            Service(id: nil, name: "Sakal Kesimi", category: .beard, durationMinutes: 20, priceInCents: 15000, isActive: true, sortOrder: 2),
            Service(id: nil, name: "Saç + Sakal", category: .haircut, durationMinutes: 45, priceInCents: 35000, isActive: true, sortOrder: 3),
            Service(id: nil, name: "Saç Şekillendirme", category: .styling, durationMinutes: 15, priceInCents: 10000, isActive: true, sortOrder: 4),
            Service(id: nil, name: "Saç Boyama", category: .coloring, durationMinutes: 60, priceInCents: 50000, isActive: true, sortOrder: 5),
            Service(id: nil, name: "Keratin Bakım", category: .treatment, durationMinutes: 90, priceInCents: 80000, isActive: true, sortOrder: 6)
        ]
        
        for service in services {
            do {
                let docRef = db.collection(AppConstants.Collections.services).document()
                var newService = service
                newService.id = docRef.documentID
                try docRef.setData(from: newService)
            } catch {
                print("Error seeding service: \(error)")
            }
        }
    }
    
    private func seedStylists() async {
        let stylists = [
            [
                "name": "Ahmet Yılmaz",
                "title": "Kıdemli Stilist",
                "experience": "12 yıl deneyim",
                "bio": "Saç kesimi ve renklendirme konusunda uzmanlaşmış, modern ve klasik tarzları harmanlayan deneyimli bir stilist. Bro's Hub'ın kurucu üyelerinden.",
                "profileImageURL": "https://picsum.photos/seed/stylist-ahmet/300/300",
                "specialties": ["Erkek Kesim", "Fade", "Sakal Şekillendirme"],
                "workPhotos": [
                    "https://picsum.photos/seed/ahmet-work1/400/500",
                    "https://picsum.photos/seed/ahmet-work2/400/500",
                    "https://picsum.photos/seed/ahmet-work3/400/500",
                    "https://picsum.photos/seed/ahmet-work4/400/500"
                ],
                "isActive": true,
                "sortOrder": 1
            ] as [String : Any],
            [
                "name": "Mehmet Demir",
                "title": "Saç Tasarımcısı",
                "experience": "8 yıl deneyim",
                "bio": "Yaratıcı saç tasarımları ve renk geçişleri konusunda uzman. Trend kesimlerin takipçisi.",
                "profileImageURL": "https://picsum.photos/seed/stylist-mehmet/300/300",
                "specialties": ["Textured Crop", "Modern Fade", "Saç Boyama"],
                "workPhotos": [
                    "https://picsum.photos/seed/mehmet-work1/400/500",
                    "https://picsum.photos/seed/mehmet-work2/400/500",
                    "https://picsum.photos/seed/mehmet-work3/400/500"
                ],
                "isActive": true,
                "sortOrder": 2
            ] as [String : Any],
            [
                "name": "Can Özkan",
                "title": "Berber Ustası",
                "experience": "15 yıl deneyim",
                "bio": "Geleneksel berberlik sanatını modern tekniklerle birleştiren usta berber. Düz jilet tıraşının uzmanı.",
                "profileImageURL": "https://picsum.photos/seed/stylist-can/300/300",
                "specialties": ["Klasik Kesim", "Düz Jilet", "Sakal Bakımı"],
                "workPhotos": [
                    "https://picsum.photos/seed/can-work1/400/500",
                    "https://picsum.photos/seed/can-work2/400/500",
                    "https://picsum.photos/seed/can-work3/400/500",
                    "https://picsum.photos/seed/can-work4/400/500",
                    "https://picsum.photos/seed/can-work5/400/500"
                ],
                "isActive": true,
                "sortOrder": 3
            ] as [String : Any]
        ]
        
        for stylist in stylists {
            do {
                try await db.collection("stylists").addDocument(data: stylist)
            } catch {
                print("Error seeding stylist: \(error)")
            }
        }
    }
    
    // MARK: - Stylists
    func fetchStylists() async throws -> [Stylist] {
        let snapshot = try await db.collection("stylists")
            .order(by: "sortOrder")
            .getDocuments()
        
        return snapshot.documents.compactMap { doc -> Stylist? in
            let data = doc.data()
            return Stylist(
                id: doc.documentID,
                name: data["name"] as? String ?? "",
                title: data["title"] as? String ?? "",
                experience: data["experience"] as? String,
                bio: data["bio"] as? String,
                profileImageURL: data["profileImageURL"] as? String,
                specialties: data["specialties"] as? [String] ?? [],
                workPhotos: data["workPhotos"] as? [String] ?? [],
                branchId: data["branchId"] as? String,
                isActive: data["isActive"] as? Bool ?? true,
                sortOrder: data["sortOrder"] as? Int ?? 0
            )
        }
    }
    
    func fetchStylists(forBranch branchId: String) async throws -> [Stylist] {
        let snapshot = try await db.collection("stylists")
            .whereField("branchId", isEqualTo: branchId)
            .whereField("isActive", isEqualTo: true)
            .order(by: "sortOrder")
            .getDocuments()
        
        return snapshot.documents.compactMap { doc -> Stylist? in
            let data = doc.data()
            return Stylist(
                id: doc.documentID,
                name: data["name"] as? String ?? "",
                title: data["title"] as? String ?? "",
                experience: data["experience"] as? String,
                bio: data["bio"] as? String,
                profileImageURL: data["profileImageURL"] as? String,
                specialties: data["specialties"] as? [String] ?? [],
                workPhotos: data["workPhotos"] as? [String] ?? [],
                branchId: data["branchId"] as? String,
                isActive: data["isActive"] as? Bool ?? true,
                sortOrder: data["sortOrder"] as? Int ?? 0
            )
        }
    }
    
    func createStylist(_ stylist: Stylist) async throws -> String {
        print("📝 Creating stylist: \(stylist.name) for branch: \(stylist.branchId ?? "N/A")")
        let docRef = db.collection("stylists").document()
        let data: [String: Any] = [
            "name": stylist.name,
            "title": stylist.title,
            "experience": stylist.experience ?? "",
            "bio": stylist.bio ?? "",
            "profileImageURL": stylist.profileImageURL ?? "",
            "specialties": stylist.specialties,
            "workPhotos": stylist.workPhotos,
            "branchId": stylist.branchId ?? "",
            "isActive": stylist.isActive,
            "sortOrder": stylist.sortOrder
        ]
        try await docRef.setData(data)
        print("✅ Stylist created with ID: \(docRef.documentID)")
        return docRef.documentID
    }
    
    func updateStylist(_ stylist: Stylist) async throws {
        guard let id = stylist.id else { return }
        let data: [String: Any] = [
            "name": stylist.name,
            "title": stylist.title,
            "experience": stylist.experience ?? "",
            "bio": stylist.bio ?? "",
            "profileImageURL": stylist.profileImageURL ?? "",
            "specialties": stylist.specialties,
            "workPhotos": stylist.workPhotos,
            "branchId": stylist.branchId ?? "",
            "isActive": stylist.isActive,
            "sortOrder": stylist.sortOrder
        ]
        try await db.collection("stylists").document(id).updateData(data)
    }
    
    func deleteStylist(id: String) async throws {
        try await db.collection("stylists").document(id).delete()
    }
    
    // MARK: - Search
    func searchServices(query: String) async throws -> [Service] {
        // Client-side filtering for MVP
        let allServices = try await fetchAllServices()
        let lowercasedQuery = query.lowercased()
        
        return allServices.filter { service in
            service.name.lowercased().contains(lowercasedQuery) ||
            service.category.displayName.lowercased().contains(lowercasedQuery)
        }
    }
    
    func searchBranches(query: String) async throws -> [Branch] {
        // Client-side filtering for MVP
        let allBranches = try await fetchAllBranches()
        let lowercasedQuery = query.lowercased()
        
        return allBranches.filter { branch in
            branch.name.lowercased().contains(lowercasedQuery) ||
            branch.district.lowercased().contains(lowercasedQuery) ||
            branch.city.lowercased().contains(lowercasedQuery)
        }
    }
}

