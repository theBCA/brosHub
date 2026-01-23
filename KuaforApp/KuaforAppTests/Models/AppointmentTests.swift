import XCTest
@testable import KuaforApp

final class AppointmentTests: XCTestCase {
    
    func testAppointmentFormatting() {
        let startDate = Date(timeIntervalSince1970: 1704067200) // 2024-01-01 00:00:00 UTC
        let appointment = Appointment(
            id: "test",
            customerId: "cust",
            customerName: "John Doe",
            customerPhone: "123",
            branchId: "branch",
            branchName: "Main Branch",
            staffId: "staff",
            staffName: "Stylist",
            serviceIds: ["svc_haircut"],
            serviceNames: ["Haircut"],
            dateTime: startDate,
            endTime: startDate.addingTimeInterval(30 * 60),
            totalDurationMinutes: 30,
            totalPriceInCents: 5000,
            status: .pending
        )
        
        XCTAssertEqual(appointment.customerName, "John Doe")
        XCTAssertEqual(appointment.formattedPrice, "₺50,00")
        XCTAssertEqual(appointment.totalDurationMinutes, 30)
    }
    
    func testStatusColors() {
        XCTAssertEqual(AppConstants.AppointmentStatus.pending.color, .orange)
        XCTAssertEqual(AppConstants.AppointmentStatus.confirmed.color, Color(red: 212/255.0, green: 175/255.0, blue: 55/255.0, opacity: 1.0))
        XCTAssertEqual(AppConstants.AppointmentStatus.completed.color, .green)
        XCTAssertEqual(AppConstants.AppointmentStatus.cancelled.color, .red)
    }
}

