//
//  task_managerTests.swift
//  task_managerTests
//
//  Created by Dana on 17/11/1447 AH.
//

import XCTest
@testable import task_manager

final class HealthKitManagerTests: XCTestCase {
    
    var hkManager: HealthKitManager!

    override func setUp() {
        super.setUp()
        // runs before every test - a fresh start
        hkManager = HealthKitManager()
    }

    override func tearDown() {
        hkManager = nil
        super.tearDown()
    }

    // Perfect recovery, zero exertion
    func testPerfectDay_ShouldReturn100() {
        let sleep = 8.0
        let hrv = 60.0
        let calories = 0.0
        let heartRate = 65.0
        
        let score = hkManager.calculateEnergyScore(sleep: sleep, hrv: hrv, calories: calories, heartRate: heartRate)
        
        XCTAssertEqual(score, 100, "A perfect night's sleep with no exertion should equal 100%.")
    }

    // Total Burnout
    func testTotalBurnout_ShouldReturnZero() {
        // 2 hours of sleep, bad HRV, and a massive workout
        let sleep = 2.0
        let hrv = 20.0
        let calories = 1000.0
        let heartRate = 120.0
        
        let score = hkManager.calculateEnergyScore(sleep: sleep, hrv: hrv, calories: calories, heartRate: heartRate)
        
        // The math = below 0, but our capping code should force it to exactly 0
        XCTAssertEqual(score, 0, "Extreme exhaustion should floor the score to 0.")
    }
    
    // Average score
    func testAverageDay_ShouldBeAround53() {
        // good sleep, moderate stress, light walking
        let sleep = 6.0
        let hrv = 45.0
        let calories = 250.0
        let heartRate = 80.0
        
        let score = hkManager.calculateEnergyScore(sleep: sleep, hrv: hrv, calories: calories, heartRate: heartRate)
        
        XCTAssertEqual(score, 53, "An average 6-hour sleep with moderate exertion should equal 53%.")
    }
}
