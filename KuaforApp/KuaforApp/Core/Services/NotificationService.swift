import Foundation
import FirebaseMessaging
import FirebaseFirestore
import UserNotifications

// MARK: - Notification Service
@MainActor
class NotificationService {
    static let shared = NotificationService()
    
    private let db = Firestore.firestore()
    
    private init() {}
    
    // MARK: - FCM Token Management
    func updateFCMTokenIfNeeded(_ token: String) async {
        guard let userId = AuthService.shared.authState.currentUser?.id else { return }
        
        do {
            try await db.collection(AppConstants.Collections.users)
                .document(userId)
                .updateData(["fcmToken": token])
        } catch {
            print("Error updating FCM token: \(error)")
        }
    }
    
    func removeFCMToken() async {
        guard let userId = AuthService.shared.authState.currentUser?.id else { return }
        
        do {
            try await db.collection(AppConstants.Collections.users)
                .document(userId)
                .updateData(["fcmToken": FieldValue.delete()])
        } catch {
            print("Error removing FCM token: \(error)")
        }
    }
    
    // MARK: - Permission Request
    func requestPermission() async -> Bool {
        do {
            let settings = try await UNUserNotificationCenter.current().requestAuthorization(
                options: [.alert, .badge, .sound]
            )
            
            if settings {
                await MainActor.run {
                    UIApplication.shared.registerForRemoteNotifications()
                }
            }
            
            return settings
        } catch {
            print("Error requesting notification permission: \(error)")
            return false
        }
    }
    
    func checkPermissionStatus() async -> UNAuthorizationStatus {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        return settings.authorizationStatus
    }
    
    // MARK: - Local Notifications
    func scheduleLocalNotification(
        id: String,
        title: String,
        body: String,
        date: Date,
        userInfo: [String: Any] = [:]
    ) async throws {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default
        content.userInfo = userInfo
        
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        try await UNUserNotificationCenter.current().add(request)
    }
    
    func cancelLocalNotification(id: String) {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [id])
    }
    
    func cancelAllLocalNotifications() {
        UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
    }
    
    // MARK: - Badge Management
    func setBadgeCount(_ count: Int) async {
        do {
            try await UNUserNotificationCenter.current().setBadgeCount(count)
        } catch {
            print("Error setting badge count: \(error)")
        }
    }
    
    func clearBadge() async {
        await setBadgeCount(0)
    }
    
    // MARK: - Appointment Reminders
    func scheduleAppointmentReminder(appointment: Appointment) async {
        guard let appointmentId = appointment.id else { return }
        
        // Schedule 24-hour reminder
        let reminder24h = appointment.dateTime.adding(hours: -24)
        if reminder24h > Date() {
            try? await scheduleLocalNotification(
                id: "\(appointmentId)_24h",
                title: "Randevu Hatırlatması",
                body: "Yarın saat \(appointment.formattedTime)'de \(appointment.branchName) şubesinde randevunuz var.",
                date: reminder24h,
                userInfo: ["type": "appointment_reminder", "appointmentId": appointmentId]
            )
        }
        
        // Schedule 1-hour reminder
        let reminder1h = appointment.dateTime.adding(hours: -1)
        if reminder1h > Date() {
            try? await scheduleLocalNotification(
                id: "\(appointmentId)_1h",
                title: "Randevu Yaklaşıyor!",
                body: "1 saat sonra \(appointment.branchName) şubesinde randevunuz var.",
                date: reminder1h,
                userInfo: ["type": "appointment_reminder", "appointmentId": appointmentId]
            )
        }
    }
    
    func cancelAppointmentReminders(appointmentId: String) {
        cancelLocalNotification(id: "\(appointmentId)_24h")
        cancelLocalNotification(id: "\(appointmentId)_1h")
    }
}

// MARK: - Push Notification Topics
extension NotificationService {
    func subscribeToTopic(_ topic: String) {
        Messaging.messaging().subscribe(toTopic: topic)
    }
    
    func unsubscribeFromTopic(_ topic: String) {
        Messaging.messaging().unsubscribe(fromTopic: topic)
    }
    
    // Subscribe to relevant topics based on user role
    func subscribeToUserTopics(user: User) {
        // All users get general announcements
        subscribeToTopic("announcements")
        
        // Role-specific topics
        switch user.role {
        case .customer:
            subscribeToTopic("customers")
        case .staff:
            subscribeToTopic("staff")
            if let branchId = user.branchId {
                subscribeToTopic("branch_\(branchId)")
            }
        case .admin:
            subscribeToTopic("staff")
            subscribeToTopic("admin")
        }
    }
    
    func unsubscribeFromAllTopics() {
        unsubscribeFromTopic("announcements")
        unsubscribeFromTopic("customers")
        unsubscribeFromTopic("staff")
        unsubscribeFromTopic("admin")
    }
}

