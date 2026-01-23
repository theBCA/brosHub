import XCTest
@testable import KuaforApp

@MainActor
final class AdminDashboardTests: XCTestCase {
    
    func testDashboardDataLoading() async {
        // Setup
        let mockService = MockFirestoreService()
        let viewModel = AdminDashboardViewModel(firestoreService: mockService)
        
        let now = Date()
        let mockAppt = Appointment(
            id: "1",
            customerId: "c1",
            customerName: "John",
            customerPhone: "123",
            branchId: "b1",
            branchName: "Branch",
            staffId: "s1",
            staffName: "Stylist",
            serviceIds: [],
            serviceNames: [],
            dateTime: now,
            endTime: now.addingTimeInterval(60 * 30),
            totalDurationMinutes: 30,
            totalPriceInCents: 0,
            status: .pending,
            notes: nil,
            createdAt: now,
            updatedAt: now,
            cancelledAt: nil,
            cancelReason: nil
        )
        mockService.mockAppointments = [mockAppt]
        
        // Execute
        await viewModel.loadDashboardData()
        
        // Assert
        XCTAssertEqual(viewModel.todayAppointmentsCount, 1, "Should count today's appointments correctly")
        XCTAssertEqual(viewModel.pendingAppointmentsCount, 1, "Should count pending appointments correctly")
        XCTAssertFalse(viewModel.isLoading, "Loading should be false after data loads")
    }
    
    func testDashboardWithMultipleAppointments() async {
        // Setup
        let mockService = MockFirestoreService()
        let viewModel = AdminDashboardViewModel(firestoreService: mockService)
        
        let now = Date()
        let pendingAppt = Appointment(
            id: "1", customerId: "c1", customerName: "John", customerPhone: "123",
            branchId: "b1", branchName: "Branch", staffId: "s1", staffName: "Stylist",
            serviceIds: [], serviceNames: [], dateTime: now, endTime: now.addingTimeInterval(1800),
            totalDurationMinutes: 30, totalPriceInCents: 5000, status: .pending
        )
        let confirmedAppt = Appointment(
            id: "2", customerId: "c2", customerName: "Jane", customerPhone: "456",
            branchId: "b1", branchName: "Branch", staffId: "s2", staffName: "Stylist2",
            serviceIds: [], serviceNames: [], dateTime: now, endTime: now.addingTimeInterval(1800),
            totalDurationMinutes: 30, totalPriceInCents: 3000, status: .confirmed
        )
        mockService.mockAppointments = [pendingAppt, confirmedAppt]
        
        // Execute
        await viewModel.loadDashboardData()
        
        // Assert
        XCTAssertEqual(viewModel.todayAppointmentsCount, 2, "Should count all today's appointments")
        XCTAssertEqual(viewModel.pendingAppointmentsCount, 1, "Should only count pending appointments")
    }
    
    func testDashboardWithNoAppointments() async {
        // Setup
        let mockService = MockFirestoreService()
        let viewModel = AdminDashboardViewModel(firestoreService: mockService)
        mockService.mockAppointments = []
        
        // Execute
        await viewModel.loadDashboardData()
        
        // Assert
        XCTAssertEqual(viewModel.todayAppointmentsCount, 0, "Should show zero when no appointments")
        XCTAssertEqual(viewModel.pendingAppointmentsCount, 0, "Should show zero pending when no appointments")
        XCTAssertFalse(viewModel.isLoading, "Loading should complete even with no data")
    }
}
