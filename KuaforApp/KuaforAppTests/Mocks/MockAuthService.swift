import XCTest
import Combine
import AuthenticationServices
@testable import KuaforApp

class MockAuthService: AuthServiceProtocol {
    @Published var authState: AuthState = .guest
    var authStatePublisher: Published<AuthState>.Publisher { $authState }
    
    var mockUser: User?
    var shouldError = false
    
    func sendVerificationCode(to phoneNumber: String) async throws {
        if shouldError { throw AuthError.invalidPhoneNumber }
    }
    
    func verifyCode(_ code: String) async throws -> User {
        if shouldError { throw AuthError.invalidVerificationCode }
        guard let user = mockUser else { throw AuthError.userNotFound }
        authState = .authenticated(user)
        return user
    }
    
    func signInWithApple(credential: ASAuthorizationAppleIDCredential, nonce: String) async throws -> User {
        if shouldError { throw AuthError.appleSignInFailed }
        guard let user = mockUser else { throw AuthError.userNotFound }
        authState = .authenticated(user)
        return user
    }
    
    func signIn(email: String, password: String) async throws -> User {
        if shouldError { throw AuthError.wrongPassword }
        guard let user = mockUser else { throw AuthError.userNotFound }
        authState = .authenticated(user)
        return user
    }
    
    func signUp(email: String, password: String, name: String) async throws -> User {
        if shouldError { throw AuthError.emailAlreadyInUse }
        guard let user = mockUser else { throw AuthError.userNotFound }
        authState = .authenticated(user)
        return user
    }
    
    func sendPasswordReset(to email: String) async throws {
        if shouldError { throw AuthError.userNotFound }
    }
    
    func signOut() throws {
        authState = .guest
    }
    
    func updateUserProfile(name: String) async throws {
        if shouldError { throw AuthError.networkError }
    }
    
    func deleteAccount() async throws {
        if shouldError { throw AuthError.networkError }
        authState = .guest
    }
}
