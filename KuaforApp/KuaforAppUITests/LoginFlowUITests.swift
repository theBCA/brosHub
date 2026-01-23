import XCTest

final class LoginFlowUITests: XCTestCase {
    
    let app = XCUIApplication()
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launch()
    }
    
    func testOnboardingAndLoginVisibility() throws {
        // This test assumes the app starts with onboarding if not completed
        // We look for elements that should be present
        
        let skipButton = app.buttons["Atla"] // "Skip" in Turkish
        if skipButton.exists {
            skipButton.tap()
        }
        
        // Verify we are on the main home screen or login sheet
        let title = app.staticTexts["KUAFÖR"]
        XCTAssertTrue(title.exists)
    }
}
