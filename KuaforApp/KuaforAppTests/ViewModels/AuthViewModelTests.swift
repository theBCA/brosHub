import XCTest
@testable import KuaforApp

@MainActor
final class AuthViewModelTests: XCTestCase {
    
    func testInitialState() {
        let mockAuth = MockAuthService()
        let viewModel = AuthViewModel(authService: mockAuth)
        
        XCTAssertEqual(viewModel.authState, .guest)
        XCTAssertFalse(viewModel.isAuthenticated)
    }
    
    func testSignInSuccess() async {
        let mockAuth = MockAuthService()
        let viewModel = AuthViewModel(authService: mockAuth)
        
        let user = User(id: "u1", phone: "123", name: "John", role: .customer, fcmToken: nil, createdAt: Date(), lastLoginAt: Date())
        mockAuth.mockUser = user
        
        viewModel.email = "test@test.com"
        viewModel.password = "password"
        
        await viewModel.signInWithEmail()
        
        // Wait briefly for state to update after sign in
        let deadline = Date().addingTimeInterval(2.0)
        while !viewModel.isAuthenticated && Date() < deadline {
            try? await Task.sleep(nanoseconds: 50_000_000) // 50ms
        }
        
        XCTAssertTrue(viewModel.isAuthenticated, "User should be authenticated after successful sign in")
        XCTAssertEqual(viewModel.currentUser?.id, "u1", "Current user ID should match the mock user")
        XCTAssertFalse(viewModel.isShowingLoginSheet, "Login sheet should be dismissed after successful sign in")
    }
    
    func testSignInFailure() async {
        let mockAuth = MockAuthService()
        let viewModel = AuthViewModel(authService: mockAuth)
        mockAuth.shouldError = true
        
        viewModel.email = "test@test.com"
        viewModel.password = "wrong"
        
        await viewModel.signInWithEmail()
        
        XCTAssertFalse(viewModel.isAuthenticated, "User should not be authenticated after failed sign in")
        XCTAssertNotNil(viewModel.error, "Error message should be set after failed sign in")
    }
    
    func testSignOut() {
        let mockAuth = MockAuthService()
        let viewModel = AuthViewModel(authService: mockAuth)
        
        // Set up authenticated state
        let user = User(id: "u1", phone: "123", name: "John", role: .customer, fcmToken: nil, createdAt: Date(), lastLoginAt: Date())
        mockAuth.mockUser = user
        mockAuth.authState = .authenticated(user)
        
        // Sign out
        viewModel.signOut()
        
        XCTAssertEqual(mockAuth.authState, .guest, "Auth state should be guest after sign out")
    }
}

