//
//  PrioritizationEngine.swift
//  task-manager
//
//  Created by Dana on 17/11/1447 AH.
//

import Foundation

class PrioritizationEngine {
    
    // rearranges tasks based on biological battery
    static func process(rawTasks: [AppTask], energyScore: Int) -> [AppTask] {
        
        return rawTasks.sorted { task1, task2 in
            
            // 1. strict deadlines at top.
            if task1.isStrictDeadline && !task2.isStrictDeadline {
                return true
            }
            if !task1.isStrictDeadline && task2.isStrictDeadline {
                return false
            }
            
            // 2. difficulty based on energy score.
            if energyScore >= 75 {
                return peakWeight(for: task1.difficulty) > peakWeight(for: task2.difficulty)
                
            } else if energyScore >= 40 {
                return conservationWeight(for: task1.difficulty) > conservationWeight(for: task2.difficulty)
                
            } else {
                return rescueWeight(for: task1.difficulty) > rescueWeight(for: task2.difficulty)
            }
        }
    }
    
    
    // (75-100%): Heavy > Medium > Light
    private static func peakWeight(for difficulty: TaskDifficulty) -> Int {
        switch difficulty {
        case .heavy: return 3
        case .medium: return 2
        case .light: return 1
        }
    }
    
    // (40-74%): Medium > Light > Heavy
    private static func conservationWeight(for difficulty: TaskDifficulty) -> Int {
        switch difficulty {
        case .medium: return 3
        case .light: return 2
        case .heavy: return 1
        }
    }
    
    // (0-39%): Light > Medium > Heavy
    private static func rescueWeight(for difficulty: TaskDifficulty) -> Int {
        switch difficulty {
        case .light: return 3
        case .medium: return 2
        case .heavy: return 1
        }
    }
}
