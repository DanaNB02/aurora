import SwiftUI

struct ContentView: View {
    @StateObject var hkManager = HealthKitManager()
    
    @State var finalEnergyScore: Int = 0
    @State var isCalculating: Bool = false
    @State var currentTasks: [AppTask] = MockData.sampleTasks
    
    var body: some View {
        VStack(spacing: 30) {
            
            VStack {
                Text("Energy Score")
                    .font(.headline)
                
                Text("\(finalEnergyScore)%")
                    .font(.system(size: 80, weight: .bold))
            }
            .padding(.top, 20)
            
            HStack(spacing: 20) {
                Button("Authorize") {
                    hkManager.requestAuthorization()
                }
                .buttonStyle(.bordered)
                
                Button(isCalculating ? "Calculating..." : "Sync Health & Sort") {
                    calculateAndSortTasks()
                }
                .buttonStyle(.borderedProminent)
                .disabled(isCalculating)
            }
            
            Divider()
            
            List(currentTasks) { task in
                VStack(alignment: .leading, spacing: 4) {
                    Text(task.title)
                        .font(.headline)
                    
                    Text("Difficulty: \(String(describing: task.difficulty).capitalized)")
                        .font(.subheadline)
                    
                    Text("Strict Deadline: \(task.isStrictDeadline ? "Yes" : "No")")
                        .font(.subheadline)
                }
            }
            .listStyle(.plain)
        }
        .padding()
    }
    

    
    private func calculateAndSortTasks() {
        isCalculating = true
        
        hkManager.fetchSleepData { sleep in
            hkManager.fetchTodayHRV { hrv in
                hkManager.fetchActiveCalories { calories in
                    hkManager.fetchAverageHeartRate { heartRate in
                        
                        // Calculate score
                        finalEnergyScore = hkManager.calculateEnergyScore(
                            sleep: sleep,
                            hrv: hrv,
                            calories: calories,
                            heartRate: heartRate
                        )
                        
                        currentTasks = PrioritizationEngine.process(
                            rawTasks: MockData.sampleTasks,
                            energyScore: finalEnergyScore
                        )
                        
                        isCalculating = false
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
