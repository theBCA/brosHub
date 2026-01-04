import Foundation
import FirebaseFirestore

// MARK: - Appointment Model
struct Appointment: Identifiable, Codable, Equatable {
    @DocumentID var id: String?
    var customerId: String
    var customerName: String
    var customerPhone: String
    var branchId: String
    var branchName: String
    var staffId: String?
    var staffName: String?
    var serviceIds: [String]
    var serviceNames: [String]
    var dateTime: Date
    var endTime: Date
    var totalDurationMinutes: Int
    var totalPriceInCents: Int
    var status: AppConstants.AppointmentStatus
    var notes: String?
    var createdAt: Date
    var updatedAt: Date?
    var cancelledAt: Date?
    var cancelReason: String?
    
    // Computed properties
    var formattedDate: String {
        dateTime.relativeDescription
    }
    
    var formattedTime: String {
        Formatters.timeFormatter.string(from: dateTime)
    }
    
    var formattedTimeRange: String {
        "\(Formatters.timeFormatter.string(from: dateTime)) - \(Formatters.timeFormatter.string(from: endTime))"
    }
    
    var formattedDateTime: String {
        Formatters.dateTimeFormatter.string(from: dateTime)
    }
    
    var formattedPrice: String {
        Formatters.formatPrice(totalPriceInCents)
    }
    
    var formattedDuration: String {
        Formatters.formatDuration(totalDurationMinutes)
    }
    
    var servicesDescription: String {
        serviceNames.joined(separator: ", ")
    }
    
    var isPast: Bool {
        dateTime.isPast
    }
    
    var isUpcoming: Bool {
        !isPast && status != .cancelled
    }
    
    var canCancel: Bool {
        !isPast && (status == .pending || status == .confirmed)
    }
    
    var canReschedule: Bool {
        canCancel
    }
    
    // MARK: - Initialization
    init(
        id: String? = nil,
        customerId: String,
        customerName: String,
        customerPhone: String,
        branchId: String,
        branchName: String,
        staffId: String? = nil,
        staffName: String? = nil,
        serviceIds: [String],
        serviceNames: [String],
        dateTime: Date,
        endTime: Date,
        totalDurationMinutes: Int,
        totalPriceInCents: Int,
        status: AppConstants.AppointmentStatus = .pending,
        notes: String? = nil,
        createdAt: Date = Date(),
        updatedAt: Date? = nil,
        cancelledAt: Date? = nil,
        cancelReason: String? = nil
    ) {
        self.id = id
        self.customerId = customerId
        self.customerName = customerName
        self.customerPhone = customerPhone
        self.branchId = branchId
        self.branchName = branchName
        self.staffId = staffId
        self.staffName = staffName
        self.serviceIds = serviceIds
        self.serviceNames = serviceNames
        self.dateTime = dateTime
        self.endTime = endTime
        self.totalDurationMinutes = totalDurationMinutes
        self.totalPriceInCents = totalPriceInCents
        self.status = status
        self.notes = notes
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.cancelledAt = cancelledAt
        self.cancelReason = cancelReason
    }
}

// MARK: - Time Slot
struct TimeSlot: Identifiable, Equatable {
    let id = UUID()
    let time: Date
    let isAvailable: Bool
    
    var formattedTime: String {
        Formatters.timeFormatter.string(from: time)
    }
}

// MARK: - Mock Data
extension Appointment {
    static let mock = Appointment(
        id: "appointment1",
        customerId: "user123",
        customerName: "Ahmet Yılmaz",
        customerPhone: "5551234567",
        branchId: "branch1",
        branchName: "Bro's Hub Kadıköy",
        staffId: "staff1",
        staffName: "Mehmet Demir",
        serviceIds: ["service1", "service5"],
        serviceNames: ["Erkek Saç Kesimi", "Sakal Tıraşı"],
        dateTime: Date().adding(days: 1).adding(hours: 2),
        endTime: Date().adding(days: 1).adding(hours: 3),
        totalDurationMinutes: 50,
        totalPriceInCents: 40000,
        status: .confirmed,
        createdAt: Date()
    )
    
    static let mockList: [Appointment] = [
        mock,
        Appointment(
            id: "appointment2",
            customerId: "user123",
            customerName: "Ahmet Yılmaz",
            customerPhone: "5551234567",
            branchId: "branch1",
            branchName: "Bro's Hub Kadıköy",
            serviceIds: ["service2"],
            serviceNames: ["Saç Boyama"],
            dateTime: Date().adding(days: 7),
            endTime: Date().adding(days: 7).adding(minutes: 90),
            totalDurationMinutes: 90,
            totalPriceInCents: 75000,
            status: .pending,
            createdAt: Date()
        ),
        Appointment(
            id: "appointment3",
            customerId: "user123",
            customerName: "Ahmet Yılmaz",
            customerPhone: "5551234567",
            branchId: "branch2",
            branchName: "Bro's Hub Beşiktaş",
            serviceIds: ["service1"],
            serviceNames: ["Erkek Saç Kesimi"],
            dateTime: Date().adding(days: -3),
            endTime: Date().adding(days: -3).adding(minutes: 30),
            totalDurationMinutes: 30,
            totalPriceInCents: 25000,
            status: .completed,
            createdAt: Date().adding(days: -10)
        )
    ]
}

