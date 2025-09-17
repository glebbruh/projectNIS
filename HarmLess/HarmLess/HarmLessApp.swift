//
//  HarmLessApp.swift
//  HarmLess
//


import SwiftUI

@main
struct HarmLessApp: App {
    var body: some Scene {
        WindowGroup {
            TabView {
                Tab("Calendar", systemImage: "calendar") {
                    NavigationStack {
                        CalendarS()
                    }
                }
                Tab("Add", systemImage: "plus") {
                    AddHabitS()
                }
                
                Tab("Statistics", systemImage: "chart.bar") {
                    StatisticsS()
                }
            }
        }
        .modelContainer(for: [HabitsDateInfo.self, Habit.self])
    }
}


