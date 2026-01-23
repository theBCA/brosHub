import Foundation
import FirebaseAuth
import FirebaseFirestore
import AuthenticationServices
import CryptoKit


// MARK: - Auth State
enum AuthState: Equatable {
    case loading
    case guest
    case authenticated(User)
    
    var isAuthenticated: Bool {
        if case .authenticated = self {
            return true
        }
        return false
    }
    
    var currentUser: User? {
        if case .authenticated(let user) = self {
            return user
        }
        return nil
    }
}

// MARK: - Auth Error
enum AuthError: LocalizedError {
    case invalidPhoneNumber
    case invalidVerificationCode
    case invalidEmail
    case invalidPassword
    case emailAlreadyInUse
    case weakPassword
    case wrongPassword
    case userNotFound
    case networkError
    case appleSignInFailed
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidPhoneNumber:
            return "Geçersiz telefon numarası"
        case .invalidVerificationCode:
            return "Geçersiz doğrulama kodu"
        case .invalidEmail:
            return "Geçersiz e-posta adresi"
        case .invalidPassword:
            return "Şifre en az 6 karakter olmalıdır"
        case .emailAlreadyInUse:
            return "Bu e-posta adresi zaten kullanımda"
        case .weakPassword:
            return "Şifre çok zayıf. En az 6 karakter kullanın."
        case .wrongPassword:
            return "Yanlış şifre"
        case .userNotFound:
            return "Kullanıcı bulunamadı"
        case .networkError:
            return "Bağlantı hatası. Lütfen tekrar deneyin."
        case .appleSignInFailed:
            return "Apple ile giriş başarısız oldu"
        case .unknown(let message):
            return message
        }
    }
}

// MARK: - Auth Service Protocol
@MainActor protocol AuthServiceProtocol: AnyObject {
    var authState: AuthState { get }
    var authStatePublisher: Published<AuthState>.Publisher { get }
    func sendVerificationCode(to phoneNumber: String) async throws
    func verifyCode(_ code: String) async throws -> User
    func signInWithApple(credential: ASAuthorizationAppleIDCredential, nonce: String) async throws -> User
    func signIn(email: String, password: String) async throws -> User
    func signUp(email: String, password: String, name: String) async throws -> User
    func sendPasswordReset(to email: String) async throws
    func signOut() throws
    func updateUserProfile(name: String) async throws
    func deleteAccount() async throws
}

// MARK: - Auth Service
@MainActor
class AuthService: ObservableObject, AuthServiceProtocol {
    static let shared = AuthService()
    
    var authStatePublisher: Published<AuthState>.Publisher { $authState }
    
    @Published private(set) var authState: AuthState = .loading
    @Published private(set) var verificationId: String?
    
    private let auth = Auth.auth()
    private let db = Firestore.firestore()
    private var authStateListener: AuthStateDidChangeListenerHandle?
    
    private init() {
        setupAuthStateListener()
    }
    
    // Note: deinit not needed for singleton - it will never be deallocated
    
    // MARK: - Auth State Listener
    private func setupAuthStateListener() {
        authStateListener = auth.addStateDidChangeListener { [weak self] _, firebaseUser in
            Task { @MainActor in
                if let firebaseUser = firebaseUser {
                    await self?.fetchUserData(uid: firebaseUser.uid)
                } else {
                    self?.authState = .guest
                }
            }
        }
    }
    
    private func fetchUserData(uid: String) async {
        var retryCount = 0
        let maxRetries = 3
        
        while retryCount < maxRetries {
            do {
                let document = try await db.collection(AppConstants.Collections.users).document(uid).getDocument()
                
                if let user = try? document.data(as: User.self) {
                    authState = .authenticated(user)
                    
                    // Update last login time
                    try? await db.collection(AppConstants.Collections.users).document(uid).updateData([
                        "lastLoginAt": FieldValue.serverTimestamp()
                    ])
                    return
                } else {
                    // If it's the first time, document might not be there yet
                    print("⚠️ User document not found for \(uid), retry \(retryCount + 1)...")
                    try await Task.sleep(nanoseconds: 1_000_000_000) // Wait 1s
                    retryCount += 1
                }
            } catch {
                print("Error fetching user data: \(error)")
                retryCount += 1
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            }
        }
        
        // Final attempt failed
        if case .loading = authState {
            // Only sign out if we were in loading state, to avoid signing out a user who just signed up
            // but the doc creation is still in progress.
            // Actually, if we reach here and it's NOT authenticated, we should probably be cautious.
            print("❌ Failed to fetch user data after retries. Signing out.")
            try? auth.signOut()
            authState = .guest
        }
    }
    
    // MARK: - Phone Auth
    func sendVerificationCode(to phoneNumber: String) async throws {
        // Format phone number for Turkey - remove all formatting
        var formattedNumber = phoneNumber.replacingOccurrences(of: " ", with: "")
            .replacingOccurrences(of: "-", with: "")
            .replacingOccurrences(of: "(", with: "")
            .replacingOccurrences(of: ")", with: "")
            .replacingOccurrences(of: ".", with: "")
        
        if !formattedNumber.hasPrefix("+") {
            if formattedNumber.hasPrefix("0") {
                formattedNumber = "+90" + formattedNumber.dropFirst()
            } else {
                formattedNumber = "+90" + formattedNumber
            }
        }
        
        print("📱 Original: \(phoneNumber)")
        print("📱 Formatted: \(formattedNumber)")
        print("📱 Expected test format: +905346171215 (no spaces)")
        
        guard formattedNumber.isValidPhoneNumber else {
            print("❌ Invalid phone number format: \(formattedNumber)")
            throw AuthError.invalidPhoneNumber
        }
        
        do {
            print("📱 Calling Firebase verifyPhoneNumber...")
            // For test numbers, Firebase should skip reCAPTCHA
            // Make sure the number in Firebase Console is: +905346171215 (no spaces)
            let verificationID = try await PhoneAuthProvider.provider().verifyPhoneNumber(
                formattedNumber,
                uiDelegate: nil
            )
            print("✅ Verification ID received: \(verificationID.prefix(20))...")
            self.verificationId = verificationID
        } catch {
            print("❌ Error sending verification code: \(error)")
            if let nsError = error as NSError? {
                print("❌ Error domain: \(nsError.domain)")
                print("❌ Error code: \(nsError.code)")
                print("❌ Error userInfo: \(nsError.userInfo)")
            }
            throw mapAuthError(error)
        }
    }
    
    func verifyCode(_ code: String) async throws -> User {
        guard let verificationId = verificationId else {
            throw AuthError.invalidVerificationCode
        }
        
        let credential = PhoneAuthProvider.provider().credential(
            withVerificationID: verificationId,
            verificationCode: code
        )
        
        do {
            let result = try await auth.signIn(with: credential)
            let user = try await createOrGetUser(from: result.user)
            authState = .authenticated(user)
            self.verificationId = nil
            return user
        } catch {
            throw mapAuthError(error)
        }
    }
    
    // MARK: - Email/Password Auth
    func signUp(email: String, password: String, name: String) async throws -> User {
        guard email.isValidEmail else {
            throw AuthError.invalidEmail
        }
        
        guard password.count >= 6 else {
            throw AuthError.invalidPassword
        }
        
        do {
            let result = try await auth.createUser(withEmail: email, password: password)
            
            // Send email verification
            try? await result.user.sendEmailVerification()
            
            let user = try await createOrGetUser(from: result.user, name: name, email: email)
            authState = .authenticated(user)
            return user
        } catch {
            throw mapAuthError(error)
        }
    }
    
    func signIn(email: String, password: String) async throws -> User {
        guard email.isValidEmail else {
            throw AuthError.invalidEmail
        }
        
        do {
            let result = try await auth.signIn(withEmail: email, password: password)
            let user = try await createOrGetUser(from: result.user)
            authState = .authenticated(user)
            return user
        } catch {
            throw mapAuthError(error)
        }
    }
    
    func sendPasswordReset(to email: String) async throws {
        guard email.isValidEmail else {
            throw AuthError.invalidEmail
        }
        
        try await auth.sendPasswordReset(withEmail: email)
    }
    
    // MARK: - Apple Sign In
    func signInWithApple(credential: ASAuthorizationAppleIDCredential, nonce: String) async throws -> User {
        guard let appleIDToken = credential.identityToken,
              let idTokenString = String(data: appleIDToken, encoding: .utf8) else {
            throw AuthError.appleSignInFailed
        }
        
        let firebaseCredential = OAuthProvider.appleCredential(
            withIDToken: idTokenString,
            rawNonce: nonce,
            fullName: credential.fullName
        )
        
        do {
            let result = try await auth.signIn(with: firebaseCredential)
            
            // Get name from Apple credential if available
            var displayName = ""
            if let fullName = credential.fullName {
                let givenName = fullName.givenName ?? ""
                let familyName = fullName.familyName ?? ""
                displayName = [givenName, familyName].filter { !$0.isEmpty }.joined(separator: " ")
            }
            
            let user = try await createOrGetUser(from: result.user, name: displayName)
            authState = .authenticated(user)
            return user
        } catch {
            throw mapAuthError(error)
        }
    }
    
    // MARK: - User Management
    private func createOrGetUser(from firebaseUser: FirebaseAuth.User, name: String = "", email: String = "") async throws -> User {
        let userRef = db.collection(AppConstants.Collections.users).document(firebaseUser.uid)
        let document = try await userRef.getDocument()
        
        if let existingUser = try? document.data(as: User.self) {
            // Update FCM token if available
            if let fcmToken = UserDefaults.standard.string(forKey: "fcmToken"),
               existingUser.fcmToken != fcmToken {
                try await userRef.updateData(["fcmToken": fcmToken])
            }
            return existingUser
        }
        
        // Create new user
        let newUser = User(
            id: firebaseUser.uid,
            phone: firebaseUser.phoneNumber ?? "",
            email: email.isEmpty ? firebaseUser.email : email,
            name: name,
            role: .customer,
            fcmToken: UserDefaults.standard.string(forKey: "fcmToken"),
            createdAt: Date(),
            lastLoginAt: Date()
        )
        
        try userRef.setData(from: newUser)
        return newUser
    }
    
    func updateUserProfile(name: String) async throws {
        guard case .authenticated(var user) = authState,
              let userId = user.id else {
            throw AuthError.userNotFound
        }
        
        user.name = name
        
        try await db.collection(AppConstants.Collections.users)
            .document(userId)
            .updateData(["name": name])
        
        authState = .authenticated(user)
    }
    
    // MARK: - Sign Out
    func signOut() throws {
        try auth.signOut()
        authState = .guest
    }
    
    // MARK: - Delete Account
    func deleteAccount() async throws {
        guard let firebaseUser = auth.currentUser,
              let userId = firebaseUser.uid as String? else {
            throw AuthError.userNotFound
        }
        
        // Delete user document
        try await db.collection(AppConstants.Collections.users).document(userId).delete()
        
        // Delete Firebase Auth user
        try await firebaseUser.delete()
        
        authState = .guest
    }
    
    // MARK: - Helper
    private func mapAuthError(_ error: Error) -> AuthError {
        let nsError = error as NSError
        
        switch nsError.code {
        case AuthErrorCode.invalidPhoneNumber.rawValue:
            return .invalidPhoneNumber
        case AuthErrorCode.invalidVerificationCode.rawValue:
            return .invalidVerificationCode
        case AuthErrorCode.invalidEmail.rawValue:
            return .invalidEmail
        case AuthErrorCode.emailAlreadyInUse.rawValue:
            return .emailAlreadyInUse
        case AuthErrorCode.weakPassword.rawValue:
            return .weakPassword
        case AuthErrorCode.wrongPassword.rawValue:
            return .wrongPassword
        case AuthErrorCode.userNotFound.rawValue:
            return .userNotFound
        case AuthErrorCode.networkError.rawValue:
            return .networkError
        default:
            return .unknown(error.localizedDescription)
        }
    }
}

// MARK: - String Extensions
extension String {
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
}

// MARK: - Apple Sign In Helper
class AppleSignInHelper: NSObject {
    private var currentNonce: String?
    private var continuation: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>?
    
    func signIn() async throws -> (credential: ASAuthorizationAppleIDCredential, nonce: String) {
        let nonce = randomNonceString()
        currentNonce = nonce
        
        let appleIDProvider = ASAuthorizationAppleIDProvider()
        let request = appleIDProvider.createRequest()
        request.requestedScopes = [.fullName, .email]
        request.nonce = sha256(nonce)
        
        let credential = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<ASAuthorizationAppleIDCredential, Error>) in
            self.continuation = continuation
            
            let authorizationController = ASAuthorizationController(authorizationRequests: [request])
            authorizationController.delegate = self
            authorizationController.performRequests()
        }
        
        return (credential, nonce)
    }
    
    private func randomNonceString(length: Int = 32) -> String {
        precondition(length > 0)
        var randomBytes = [UInt8](repeating: 0, count: length)
        let errorCode = SecRandomCopyBytes(kSecRandomDefault, randomBytes.count, &randomBytes)
        if errorCode != errSecSuccess {
            fatalError("Unable to generate nonce. SecRandomCopyBytes failed with OSStatus \(errorCode)")
        }
        
        let charset: [Character] = Array("0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._")
        let nonce = randomBytes.map { byte in
            charset[Int(byte) % charset.count]
        }
        
        return String(nonce)
    }
    
    private func sha256(_ input: String) -> String {
        let inputData = Data(input.utf8)
        let hashedData = SHA256.hash(data: inputData)
        let hashString = hashedData.compactMap { String(format: "%02x", $0) }.joined()
        return hashString
    }
}

extension AppleSignInHelper: ASAuthorizationControllerDelegate {
    func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
        if let appleIDCredential = authorization.credential as? ASAuthorizationAppleIDCredential {
            continuation?.resume(returning: appleIDCredential)
        } else {
            continuation?.resume(throwing: AuthError.appleSignInFailed)
        }
        continuation = nil
    }
    
    func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: Error) {
        continuation?.resume(throwing: error)
        continuation = nil
    }
}

