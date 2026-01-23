import Foundation
@testable import KuaforApp

class MockFirestoreService: FirestoreServiceProtocol {
    var mockUser: User?
    var mockBranch: Branch?
    var mockAppointments: [Appointment] = []
    var mockCustomers: [User] = []
    var mockStylists: [Stylist] = []
    var mockServices: [Service] = []
    var mockTimeSlots: [TimeSlot] = []
    var mockContent: [Content] = []
    var mockHairStyles: [HairStyle] = []
    var mockAnnouncements: [Announcement] = []
    
    func fetchUser(_ uid: String) async throws -> User? { return mockUser }
    func fetchBranch(id: String) async throws -> Branch? { return mockBranch }
    func fetchAllBranches() async throws -> [Branch] { return [mockBranch].compactMap { $0 } }
    func fetchBranches() async throws -> [Branch] { return [mockBranch].compactMap { $0 } }
    
    func fetchAppointments(forBranch branchId: String, date: Date) async throws -> [Appointment] {
        return mockAppointments
    }
    
    func fetchAppointments(forStaff staffId: String, date: Date) async throws -> [Appointment] {
        return mockAppointments
    }
    
    func fetchAppointments(forCustomer customerId: String) async throws -> [Appointment] {
        return mockAppointments
    }
    
    func fetchUpcomingAppointments(forCustomer customerId: String) async throws -> [Appointment] {
        return mockAppointments
    }
    
    func fetchAllAppointments(forDate date: Date) async throws -> [Appointment] {
        return mockAppointments
    }
    
    func updateAppointmentStatus(appointmentId: String, status: AppConstants.AppointmentStatus, cancelReason: String?) async throws { }
    
    func rescheduleAppointment(appointmentId: String, newDateTime: Date, newEndTime: Date) async throws { }
    
    func fetchAllCustomers(limit: Int) async throws -> [User] {
        return mockCustomers
    }
    
    func fetchCustomers(forBranch branchId: String) async throws -> [User] {
        return mockCustomers
    }
    
    func searchCustomers(query: String) async throws -> [User] {
        return mockCustomers
    }
    
    func fetchStylists() async throws -> [Stylist] { return mockStylists }
    func fetchStylists(forBranch branchId: String) async throws -> [Stylist] { return mockStylists }
    
    func fetchServices(forBranch branchId: String) async throws -> [Service] { return mockServices }
    func fetchServices() async throws -> [Service] { return mockServices }
    func fetchAllServices() async throws -> [Service] { return mockServices }
    
    func searchServices(query: String) async throws -> [Service] { return mockServices }
    func searchBranches(query: String) async throws -> [Branch] { return [mockBranch].compactMap { $0 } }
    
    func fetchAvailableTimeSlots(branchId: String, staffId: String?, date: Date, duration: Int) async throws -> [TimeSlot] {
        return mockTimeSlots
    }
    
    func createAppointment(_ appointment: Appointment) async throws -> String { return "mock_apt_id" }
    
    func createBranch(_ branch: Branch) async throws {}
    func updateBranch(_ branch: Branch) async throws {}
    func deleteBranch(id: String) async throws {}
    
    func createStylist(_ stylist: Stylist) async throws -> String { return "mock_stylist_id" }
    func updateStylist(_ stylist: Stylist) async throws {}
    func deleteStylist(id: String) async throws {}
    
    func createService(_ service: Service) async throws {}
    func updateService(_ service: Service) async throws {}
    func deleteService(id: String) async throws {}
    
    func fetchArticles(limit: Int) async throws -> [Content] { return mockContent }
    func fetchVideos(limit: Int) async throws -> [Content] { return mockContent }
    func incrementContentViewCount(contentId: String) async throws {}
    func fetchFeaturedHairStyles() async throws -> [HairStyle] { return mockHairStyles }
    func fetchHairStyles(category: String?, limit: Int) async throws -> [HairStyle] { return mockHairStyles }
    func fetchActiveAnnouncements() async throws -> [Announcement] { return mockAnnouncements }
    func createContent(_ content: Content) async throws -> String { return "mock_content_id" }
    func createAnnouncement(_ announcement: Announcement) async throws -> String { return "mock_announcement_id" }
    func seedInitialDataIfNeeded() async {}
}
