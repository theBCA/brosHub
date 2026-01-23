//
//  KuaforAppTests.swift
//  KuaforAppTests
//
//  Created by berk.arslan on 23.01.2026.
//

import XCTest
@testable import KuaforApp

/// Integration tests for core app functionality
final class KuaforAppTests: XCTestCase {

    func testAppConstantsAreValid() {
        // Verify appointment statuses are properly defined
        XCTAssertEqual(AppConstants.AppointmentStatus.pending.rawValue, "pending")
        XCTAssertEqual(AppConstants.AppointmentStatus.confirmed.rawValue, "confirmed")
        XCTAssertEqual(AppConstants.AppointmentStatus.completed.rawValue, "completed")
        XCTAssertEqual(AppConstants.AppointmentStatus.cancelled.rawValue, "cancelled")
        
        // Verify status display names are localized
        XCTAssertFalse(AppConstants.AppointmentStatus.pending.displayName.isEmpty)
        XCTAssertFalse(AppConstants.AppointmentStatus.confirmed.displayName.isEmpty)
    }
    
    func testUserRolesAreValid() {
        // Verify all user roles are properly defined
        let roles: [User.Role] = [.customer, .staff, .admin]
        
        for role in roles {
            XCTAssertFalse(role.rawValue.isEmpty, "Role \(role) should have a valid rawValue")
        }
    }
    
    func testServiceCategoriesAreValid() {
        // Verify service categories are properly defined
        let categories: [Service.Category] = [.haircut, .coloring, .treatment, .styling, .beard]
        
        for category in categories {
            XCTAssertFalse(category.rawValue.isEmpty, "Category \(category) should have a valid rawValue")
        }
    }
}
