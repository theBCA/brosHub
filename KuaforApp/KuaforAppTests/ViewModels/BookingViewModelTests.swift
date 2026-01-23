import XCTest
@testable import KuaforApp

@MainActor
final class BookingViewModelTests: XCTestCase {
    
    func testBookingCalculations() {
        let mockService = MockFirestoreService()
        let viewModel = BookingView.BookingViewModel(firestoreService: mockService)
        
        let service1 = Service(id: "s1", name: "Cut", category: .haircut, durationMinutes: 30, priceInCents: 5000)
        let service2 = Service(id: "s2", name: "Wash", category: .haircut, durationMinutes: 15, priceInCents: 2000)
        
        viewModel.selectedServices = [service1, service2]
        
        XCTAssertEqual(viewModel.totalDuration, 45, "Total duration should be sum of all services")
        XCTAssertEqual(viewModel.totalPrice, 7000, "Total price should be sum of all services")
    }
    
    func testBookingWithSingleService() {
        let mockService = MockFirestoreService()
        let viewModel = BookingView.BookingViewModel(firestoreService: mockService)
        
        let service = Service(id: "s1", name: "Haircut", category: .haircut, durationMinutes: 45, priceInCents: 8000)
        viewModel.selectedServices = [service]
        
        XCTAssertEqual(viewModel.totalDuration, 45, "Should calculate duration for single service")
        XCTAssertEqual(viewModel.totalPrice, 8000, "Should calculate price for single service")
    }
    
    func testBookingWithNoServices() {
        let mockService = MockFirestoreService()
        let viewModel = BookingView.BookingViewModel(firestoreService: mockService)
        
        viewModel.selectedServices = []
        
        XCTAssertEqual(viewModel.totalDuration, 0, "Duration should be zero with no services")
        XCTAssertEqual(viewModel.totalPrice, 0, "Price should be zero with no services")
    }
    
    func testBookingWithMultipleExpensiveServices() {
        let mockService = MockFirestoreService()
        let viewModel = BookingView.BookingViewModel(firestoreService: mockService)
        
        let service1 = Service(id: "s1", name: "Haircut", category: .haircut, durationMinutes: 60, priceInCents: 15000)
        let service2 = Service(id: "s2", name: "Color", category: .coloring, durationMinutes: 120, priceInCents: 25000)
        let service3 = Service(id: "s3", name: "Treatment", category: .treatment, durationMinutes: 30, priceInCents: 10000)
        
        viewModel.selectedServices = [service1, service2, service3]
        
        XCTAssertEqual(viewModel.totalDuration, 210, "Should handle long duration bookings")
        XCTAssertEqual(viewModel.totalPrice, 50000, "Should handle expensive service combinations")
    }
}
