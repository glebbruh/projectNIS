//
//  HabitsM.swift
//  HarmLess
//

import SwiftData
import Foundation
import SwiftUI

@Model
final class HabitsDateInfo {
    @Attribute(.unique) var date: Date
    var alcohol = AlcoholRecord()
    var smoking = SmokingRecord()
    var habits: [HabitsRecord] = []
    var habitTypes: [Habit] = []
    
    init(date: Date) {
        self.date = date
    }
}

@Model
final class HabitsRecord {
    var type: String
    var count: Double
    
    init(type: String, count: Double) {
        self.type = type
        self.count = count
    }
}

@Model
final class SmokingRecord{
    var count: Double = 0
    var cigarettes: Int = 0
    var puffs: Int = 0

    init() { }
    
    func UpdatePuffsNumber(_ number: Int) {
        puffs = number
        UpdateCount()
    }
    
    func UpdateCigarettesNumber(_ number: Int) {
        cigarettes = number
        UpdateCount()
    }
    
    func AddCigarettes(_ number: Int) {
        if number < 0 && cigarettes + number < 0 {
            cigarettes = 0
            return
        }
        cigarettes += number
        UpdateCount()
    }
    
    func AddPuffs(_ number: Int) {
        if number < 0 && puffs + number < 0 {
            cigarettes = 0
            return
        }
        puffs += number
        UpdateCount()
    }
    
    func UpdateCount() {
        count = Double(cigarettes) + Double(puffs) * 0.06
    }
}

@Model
final class AlcoholRecord {
    var count: Double = 0
    @Relationship(deleteRule: .cascade)
    var drinks: [Drink] = []
    
    init() { }
    
    func AddDrink(name: String, percentage: Double, volume: Double) {
        count += percentage * volume / 100
        if drinks.first(where: { $0.name == name }) != nil {
            drinks.first(where: { $0.name == name })?.count += 1
        }
        else {
            drinks.append(Drink(name: name, percentage: percentage, volume: volume))
        }
    }
    
    func DeleteDrink(name: String, percentage: Double, volume: Double) {
        guard let context = modelContext else { return }
        
        if drinks.first(where: { $0.name == name })?.count == 1 {
            for i in 0..<drinks.count {
                if drinks[i].name == name {
                    count -= percentage * volume / 100
                    context.delete(drinks[i])
                    drinks.remove(at: i)
                    break
                }
            }
        }
        else {
            drinks.first(where: { $0.name == name })?.count -= 1
            count -= percentage * volume / 100
        }
    }
    
}

@Model
final class Drink : Identifiable {
    @Attribute(.unique) var id = UUID()
    var name: String
    var percentage: Double
    var volume: Double
    var count: Int
    
    
    init(name: String, percentage: Double, volume: Double, count: Int = 1) {
        self.name = name
        self.percentage = percentage
        self.volume = volume
        self.count = count
    }
}

@Model
final class Habit : Identifiable {
    var id = UUID()
    var name : String
//    var def : Bool = false
    
    init(_ name: String) {
        self.name = name
    }
    
//    func toggleDef() {
//        def = !def
//    }
}

extension Color {
    static let myGreen = Color(.sRGB, red: 127/255, green: 193/255, blue: 156/255)
    static let myRed = Color(.sRGB, red: 231/255, green: 151/255, blue: 128/255)
}
