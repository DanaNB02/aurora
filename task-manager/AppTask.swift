//
//  AppTask.swift
//  task-manager
//
//  Created by Dana on 17/11/1447 AH.
//

import Foundation

enum TaskDifficulty {
    case light
    case medium
    case heavy
}

struct AppTask: Identifiable {
    let id = UUID()
    let title: String
    let difficulty: TaskDifficulty
    let isStrictDeadline: Bool       // True = must happen today, False = can be moved
}

// A Mock Database to test our algorithm
struct MockData {
    static let sampleTasks: [AppTask] = [
        AppTask(title: "Reply to 5 Emails", difficulty: .light, isStrictDeadline: false),
        AppTask(title: "Pay Phone Bill", difficulty: .light, isStrictDeadline: true),
        AppTask(title: "Design App UI", difficulty: .heavy, isStrictDeadline: false),
        AppTask(title: "Submit Final Project", difficulty: .heavy, isStrictDeadline: true),
        AppTask(title: "Read Chapter 4", difficulty: .medium, isStrictDeadline: false)
    ]
}
