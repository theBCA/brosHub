import Foundation
import SwiftUI
import Combine
import AuthenticationServices

// MARK: - Auth ViewModel
@MainActor
class AuthViewModel: ObservableObject {
    @Published var authState: AuthState = .guest // Start as guest in preview mode
    @Published var isShowingLoginSheet = false
    
    // Phone auth
    @Published var phoneNumber = ""
    @Published var verificationCode = ""
    
    // Email auth
    @Published var email = ""
    @Published var password = ""
    @Published var confirmPassword = ""
    @Published var userName = ""
    @Published var isSignUpMode = false
    
    @Published var isLoading = false
    @Published var error: String?
    @Published var successMessage: String?
    @Published var loginStep: LoginStep = .selectMethod
    
    // Pending action after login
    var pendingAction: (() -> Void)?
    
    // Preview mode flag
    // Change to false when GoogleService-Info.plist is added
    private let previewMode = false
    
    enum LoginStep {
        case selectMethod  // Choose between phone, email, or Apple
        case phone         // Phone number input
        case verification  // SMS code verification
        case email         // Email/password input
    }
    
    private var authService: AuthService?
    private let appleSignInHelper = AppleSignInHelper()
    private var cancellables = Set<AnyCancellable>()
    
    // Mock user for preview mode
    private let mockUser = User(
        id: "mock-user-123",
        phone: "+90 555 123 4567",
        name: "Test Kullanıcı",
        role: .customer,
        fcmToken: nil,
        createdAt: Date(),
        lastLoginAt: Date()
    )
    
    init() {
        if previewMode {
            // In preview mode, start as authenticated with mock user for testing booking
            authState = .authenticated(mockUser)
        } else {
            // Only initialize AuthService when not in preview mode
            authService = AuthService.shared
            
            // Observe auth state changes using Combine
            authService?.$authState
                .receive(on: DispatchQueue.main)
                .sink { [weak self] newState in
                    print("🔄 AuthState changed: \(newState)")
                    self?.authState = newState
                }
                .store(in: &cancellables)
            
            // Initial state
            authState = authService?.authState ?? .guest
        }
    }
    
    var isAuthenticated: Bool {
        authState.isAuthenticated
    }
    
    var currentUser: User? {
        if previewMode {
            return mockUser
        }
        return authState.currentUser
    }
    
    var isAdmin: Bool {
        currentUser?.isAdmin ?? false
    }
    
    var isStaff: Bool {
        currentUser?.isStaff ?? false
    }
    
    // MARK: - Login Actions
    func showLoginSheet(pendingAction: (() -> Void)? = nil) {
        self.pendingAction = pendingAction
        isShowingLoginSheet = true
        resetLoginState()
    }
    
    func dismissLoginSheet() {
        isShowingLoginSheet = false
        resetLoginState()
    }
    
    private func resetLoginState() {
        phoneNumber = ""
        verificationCode = ""
        email = ""
        password = ""
        confirmPassword = ""
        userName = ""
        isSignUpMode = false
        error = nil
        successMessage = nil
        loginStep = .selectMethod
    }
    
    // MARK: - Phone Auth
    func sendVerificationCode() async {
        guard !phoneNumber.isEmpty else {
            error = "Telefon numarası giriniz"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            try await authService?.sendVerificationCode(to: phoneNumber)
            loginStep = .verification
        } catch let authError as AuthError {
            error = authError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func verifyCode() async {
        guard verificationCode.count == 6 else {
            error = "6 haneli doğrulama kodunu giriniz"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            let user = try await authService?.verifyCode(verificationCode)
            print("✅ Login successful! User: \(user?.name ?? "Unknown")")
            print("✅ User role: \(user?.role.rawValue ?? "unknown")")
            
            // Explicitly sync authState (should already be updated via Combine, but ensure it)
            if let service = authService {
                self.authState = service.authState
            }
            
            isShowingLoginSheet = false
            
            // Execute pending action
            pendingAction?()
            pendingAction = nil
            
            resetLoginState()
        } catch let authError as AuthError {
            error = authError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Apple Sign In
    func signInWithApple() async {
        isLoading = true
        error = nil
        
        do {
            let (credential, nonce) = try await appleSignInHelper.signIn()
            _ = try await authService?.signInWithApple(credential: credential, nonce: nonce)
            isShowingLoginSheet = false
            
            // Execute pending action
            pendingAction?()
            pendingAction = nil
            
            resetLoginState()
        } catch let authError as AuthError {
            error = authError.errorDescription
        } catch {
            // User cancelled - don't show error
            if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                self.error = error.localizedDescription
            }
        }
        
        isLoading = false
    }
    
    // MARK: - Email Auth
    func signInWithEmail() async {
        guard !email.isEmpty else {
            error = "E-posta adresinizi girin"
            return
        }
        
        guard !password.isEmpty else {
            error = "Şifrenizi girin"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            _ = try await authService?.signIn(email: email, password: password)
            isShowingLoginSheet = false
            
            // Execute pending action
            pendingAction?()
            pendingAction = nil
            
            resetLoginState()
        } catch let authError as AuthError {
            error = authError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func signUpWithEmail() async {
        guard !userName.isEmpty else {
            error = "Adınızı girin"
            return
        }
        
        guard !email.isEmpty else {
            error = "E-posta adresinizi girin"
            return
        }
        
        guard password.count >= 6 else {
            error = "Şifre en az 6 karakter olmalıdır"
            return
        }
        
        guard password == confirmPassword else {
            error = "Şifreler eşleşmiyor"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            _ = try await authService?.signUp(email: email, password: password, name: userName)
            isShowingLoginSheet = false
            
            // Execute pending action
            pendingAction?()
            pendingAction = nil
            
            resetLoginState()
        } catch let authError as AuthError {
            error = authError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    func sendPasswordReset() async {
        guard !email.isEmpty else {
            error = "Şifre sıfırlama için e-posta adresinizi girin"
            return
        }
        
        isLoading = true
        error = nil
        
        do {
            try await authService?.sendPasswordReset(to: email)
            successMessage = "Şifre sıfırlama e-postası gönderildi"
        } catch let authError as AuthError {
            error = authError.errorDescription
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Sign Out
    func signOut() {
        do {
            // Remove FCM token before signing out
            Task {
                await NotificationService.shared.removeFCMToken()
            }
            
            try authService?.signOut()
        } catch {
            self.error = error.localizedDescription
        }
    }
    
    // MARK: - Profile Update
    func updateName(_ name: String) async {
        isLoading = true
        error = nil
        
        do {
            try await authService?.updateUserProfile(name: name)
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
    
    // MARK: - Delete Account
    func deleteAccount() async {
        isLoading = true
        error = nil
        
        do {
            try await authService?.deleteAccount()
        } catch {
            self.error = error.localizedDescription
        }
        
        isLoading = false
    }
}

