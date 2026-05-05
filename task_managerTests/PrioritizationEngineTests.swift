//
//  PrioritizationEngineTests.swift
//  task-manager
//
//  Created by Dana on 17/11/1447 AH.
//

import XCTest
@testable import task_manager

final class PrioritizationEngineTests: XCTestCase {

    // fake tasks
    let heavyTask = AppTask(title: "Design Database", difficulty: .heavy, isStrictDeadline: false)
    let mediumTask = AppTask(title: "Read Chapter", difficulty: .medium, isStrictDeadline: false)
    let lightTask = AppTask(title: "Reply to Email", difficulty: .light, isStrictDeadline: false)
    let strictTask = AppTask(title: "Pay Rent", difficulty: .light, isStrictDeadline: true)
    
    var rawTasks: [AppTask] = []

    override func setUp() {
        super.setUp()
        // Shuffle tasks before every test
        rawTasks = [mediumTask, strictTask, heavyTask, lightTask]
    }

    // Test 1 - strict deadlines.
    func testStrictDeadline_AlwaysFloatsToTop() {
        let sortedTasks = PrioritizationEngine.process(rawTasks: rawTasks, energyScore: 50)
        
        // test: stric tasks at the top.
        XCTAssertEqual(sortedTasks[0].title, "Pay Rent", "Strict deadlines must always be first.")
    }

    // Test 2 - high energy with no strict deadlines.
    func testPeakMode_SortsHeavyFirst() {
        let normalTasks = [lightTask, mediumTask, heavyTask]
        let sortedTasks = PrioritizationEngine.process(rawTasks: normalTasks, energyScore: 90)
        
        // Heavy -> Medium -> Light
        XCTAssertEqual(sortedTasks[0].title, "Design Database")
        XCTAssertEqual(sortedTasks[1].title, "Read Chapter")
        XCTAssertEqual(sortedTasks[2].title, "Reply to Email")
    }
    
    // Test 3 - low energy with no strict deadlines.
    func testRescueMode_SortsLightFirst() {
        let normalTasks = [heavyTask, mediumTask, lightTask]
        let sortedTasks = PrioritizationEngine.process(rawTasks: normalTasks, energyScore: 20)
        
        // Light -> Medium -> Heavy
        XCTAssertEqual(sortedTasks[0].title, "Reply to Email")
        XCTAssertEqual(sortedTasks[1].title, "Read Chapter")
        XCTAssertEqual(sortedTasks[2].title, "Design Database", "Heavy tasks must be pushed to the bottom in Rescue Mode.")
    }
}
