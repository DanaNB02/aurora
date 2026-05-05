import Foundation
import HealthKit
import Combine

class HealthKitManager: ObservableObject {
    // access point to the Health database.
    let healthStore = HKHealthStore()
    
    // ask the user for permission
    func requestAuthorization() {
        // is HealthKit available on this device.
        guard HKHealthStore.isHealthDataAvailable() else {
            print("HealthKit is not available on this device.")
            return
        }
        
        // data to read
        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        let hrvType = HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN)!
        let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate)!
        let caloriesType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned)!
        
        let typesToRead: Set = [sleepType, hrvType, heartRateType, caloriesType]
        
        // show the permission screen
        healthStore.requestAuthorization(toShare: nil, read: typesToRead) { success, error in
            if success {
                print("Permission granted.")
            } else {
                print("Permission denied or error: \(String(describing: error))")
            }
        }
    }
    
    // 1. Fetch sleep data
    func fetchSleepData(completion: @escaping (Double) -> Void) {
        
        guard let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis) else {
            completion(0.0)
            return
        }

        let endDate = Date()
        let startDate = Calendar.current.date(byAdding: .day, value: -1, to: endDate)
        let predicate = HKQuery.predicateForSamples(withStart: startDate, end: endDate, options: .strictStartDate)

        let query = HKSampleQuery(sampleType: sleepType, predicate: predicate, limit: 0, sortDescriptors: nil) { _, results, error in
            
            guard let samples = results as? [HKCategorySample], error == nil else {
                print("Failed to fetch sleep: \(error?.localizedDescription ?? "No data")")
                completion(0.0)
                return
            }

            var totalSleepMinutes = 0.0
            
            for sample in samples {
                if sample.value == HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue ||
                   sample.value == HKCategoryValueSleepAnalysis.asleepCore.rawValue ||
                   sample.value == HKCategoryValueSleepAnalysis.asleepDeep.rawValue ||
                   sample.value == HKCategoryValueSleepAnalysis.asleepREM.rawValue {
                    
                    let duration = sample.endDate.timeIntervalSince(sample.startDate) / 60.0
                    totalSleepMinutes += duration
                }
            }

            let totalSleepHours = totalSleepMinutes / 60.0
            DispatchQueue.main.async {
                completion(totalSleepHours)
            }
        }

        healthStore.execute(query)
    }

    // 2. Fetch HRV - average for today
    func fetchTodayHRV(completion: @escaping (Double) -> Void) {
        guard let hrvType = HKObjectType.quantityType(forIdentifier: .heartRateVariabilitySDNN) else { return completion(0.0) }
        
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: Date()), end: Date(), options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: hrvType, quantitySamplePredicate: predicate, options: .discreteAverage) { _, result, _ in
            let hrv = result?.averageQuantity()?.doubleValue(for: HKUnit.secondUnit(with: .milli)) ?? 0.0
            DispatchQueue.main.async { completion(hrv) }
        }
        healthStore.execute(query)
    }

    // 3. Fetch active calorie - sum for today
    func fetchActiveCalories(completion: @escaping (Double) -> Void) {
        guard let calType = HKObjectType.quantityType(forIdentifier: .activeEnergyBurned) else { return completion(0.0) }
        
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: Date()), end: Date(), options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: calType, quantitySamplePredicate: predicate, options: .cumulativeSum) { _, result, _ in
            let calories = result?.sumQuantity()?.doubleValue(for: HKUnit.kilocalorie()) ?? 0.0
            DispatchQueue.main.async { completion(calories) }
        }
        healthStore.execute(query)
    }

    // 4. Fetch heart rate - average for today
    func fetchAverageHeartRate(completion: @escaping (Double) -> Void) {
        guard let hrType = HKObjectType.quantityType(forIdentifier: .heartRate) else { return completion(0.0) }
        let predicate = HKQuery.predicateForSamples(withStart: Calendar.current.startOfDay(for: Date()), end: Date(), options: .strictStartDate)
        
        let query = HKStatisticsQuery(quantityType: hrType, quantitySamplePredicate: predicate, options: .discreteAverage) { _, result, _ in
            let hr = result?.averageQuantity()?.doubleValue(for: HKUnit(from: "count/min")) ?? 0.0
            DispatchQueue.main.async { completion(hr) }
        }
        healthStore.execute(query)
    }

    // CALCULATIONS
    func calculateEnergyScore(sleep: Double, hrv: Double, calories: Double, heartRate: Double) -> Int {
        // 1. Baselines - user can change later
        let sleepGoal = 8.0
        let hrvBaseline = 60.0
        let calorieGoal = 500.0
        let restingHR = 65.0
        
        // 2. Recovery
        let sleepScore = min((sleep / sleepGoal) * 100, 100)
        let hrvScore = min((hrv / hrvBaseline) * 100, 100)
        let totalRecovery = (sleepScore * 0.60) + (hrvScore * 0.40)
        
        // 3. Exertion
        let calExertion = min((calories / calorieGoal) * 100, 100)
        // HR spikes - if HR is higher than resting, add exertion
        let hrExertion = max(0, min(((heartRate - restingHR) / 40.0) * 100, 100))
        
        let totalExertion = (calExertion * 0.50) + (hrExertion * 0.50)
        
        // 4. Final energy score
        var finalEnergy = totalRecovery - (totalExertion * 0.5)
        
        // 0 - 100
        finalEnergy = max(0, min(finalEnergy, 100))
        
        return Int(finalEnergy)
    }
} 
