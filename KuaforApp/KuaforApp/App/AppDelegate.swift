import UIKit
import FirebaseCore
import FirebaseAuth
import FirebaseMessaging
import UserNotifications

class AppDelegate: NSObject, UIApplicationDelegate {
    
    // Set to true to preview UI without Firebase
    // Change to false when GoogleService-Info.plist is added
    private let previewMode = false
    
    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil
    ) -> Bool {
        
        // Only configure Firebase if not in preview mode
        if !previewMode {
            // Configure Firebase
            FirebaseApp.configure()
            
            // Set up push notifications
            setupPushNotifications(application)
            
            // Set messaging delegate
            Messaging.messaging().delegate = self
            
            // Seed initial data if needed (branches, services, stylists)
            Task {
                await FirestoreService.shared.seedInitialDataIfNeeded()
            }
        }
        
        return true
    }
    
    private func setupPushNotifications(_ application: UIApplication) {
        UNUserNotificationCenter.current().delegate = self
        
        let authOptions: UNAuthorizationOptions = [.alert, .badge, .sound]
        UNUserNotificationCenter.current().requestAuthorization(
            options: authOptions,
            completionHandler: { _, _ in }
        )
        
        application.registerForRemoteNotifications()
    }
    
    // MARK: - Remote Notifications
    
    /// Handle APNs token registration
    /// Required for Phone Auth when FirebaseAppDelegateProxyEnabled is false
    func application(
        _ application: UIApplication,
        didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data
    ) {
        // Pass token to Firebase Auth (required for Phone Auth)
        Auth.auth().setAPNSToken(deviceToken, type: .unknown)
        
        // Pass token to Firebase Messaging (for FCM)
        Messaging.messaging().apnsToken = deviceToken
    }
    
    func application(
        _ application: UIApplication,
        didFailToRegisterForRemoteNotificationsWithError error: Error
    ) {
        print("Failed to register for remote notifications: \(error.localizedDescription)")
    }
    
    /// Handle silent push notifications for Phone Auth verification
    /// Required when FirebaseAppDelegateProxyEnabled is false
    func application(
        _ application: UIApplication,
        didReceiveRemoteNotification notification: [AnyHashable: Any],
        fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void
    ) {
        // Pass notification to Firebase Auth first
        if Auth.auth().canHandleNotification(notification) {
            completionHandler(.noData)
            return
        }
        
        // If not handled by Auth, it's a regular notification
        // Handle other notifications here if needed
        completionHandler(.noData)
    }
    
    /// Handle reCAPTCHA redirect URL for Phone Auth
    /// Required when FirebaseAppDelegateProxyEnabled is false
    func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey: Any] = [:]
    ) -> Bool {
        print("📱 AppDelegate: Received URL: \(url.absoluteString)")
        print("📱 URL scheme: \(url.scheme ?? "nil")")
        print("📱 URL host: \(url.host ?? "nil")")
        
        // Pass URL to Firebase Auth for reCAPTCHA verification
        if Auth.auth().canHandle(url) {
            print("✅ Firebase Auth can handle this URL")
            return true
        }
        
        print("⚠️ Firebase Auth cannot handle this URL")
        // Handle other URLs if needed
        return false
    }
}

// MARK: - UNUserNotificationCenterDelegate
extension AppDelegate: UNUserNotificationCenterDelegate {
    
    // Handle foreground notifications
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .badge, .sound])
    }
    
    // Handle notification tap
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let userInfo = response.notification.request.content.userInfo
        handleNotificationTap(userInfo: userInfo)
        completionHandler()
    }
    
    private func handleNotificationTap(userInfo: [AnyHashable: Any]) {
        // Handle different notification types
        if let type = userInfo["type"] as? String {
            switch type {
            case "appointment_reminder":
                NotificationCenter.default.post(
                    name: .openAppointments,
                    object: nil,
                    userInfo: userInfo
                )
            case "chat_message":
                NotificationCenter.default.post(
                    name: .openChat,
                    object: nil,
                    userInfo: userInfo
                )
            default:
                break
            }
        }
    }
}

// MARK: - MessagingDelegate
extension AppDelegate: MessagingDelegate {
    
    func messaging(_ messaging: Messaging, didReceiveRegistrationToken fcmToken: String?) {
        guard let token = fcmToken else { return }
        
        // Store FCM token for later use when user logs in
        UserDefaults.standard.set(token, forKey: "fcmToken")
        
        // If user is already logged in, update their FCM token
        Task {
            await NotificationService.shared.updateFCMTokenIfNeeded(token)
        }
    }
}

// MARK: - Notification Names
extension Notification.Name {
    static let openAppointments = Notification.Name("openAppointments")
    static let openChat = Notification.Name("openChat")
}

