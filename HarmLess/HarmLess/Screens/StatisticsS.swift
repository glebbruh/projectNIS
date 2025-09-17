//
//  StatisticsS.swift
//  HarmLess
//

import Foundation
import SwiftUI
import SwiftData
import Charts

struct StatisticsS: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \HabitsDateInfo.date, order: .forward) var habits: [HabitsDateInfo]
    @Query var habitTypes : [Habit]
    
    @State private var filter: String = "None"
    @State private var range: StatsRange = .week
    
    private var today: Date {
        Calendar.current.startOfDay(for: Date())
    }
    
    private var domainStart: Date {
        Calendar.current.date(byAdding: .day, value: -180, to: today)!
    }
    
    @State private var scrollX: Date = Date()
    
    var body: some View {
        VStack {
            Text("Statistics")
                .font(.system(size: 28, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .trailing)
                .padding(.top)
                .padding(.horizontal)
            
            Divider()
                .background(.gray)
                .padding(.horizontal)
                .padding(.top, 5)
            
            if filter != "None" {
                Picker("Range", selection: $range) {
                    ForEach(StatsRange.allCases) { range in
                        Text(range.rawValue).tag(range)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                .padding(.top)
                .onChange(of: range) { _, _ in
                    scrollX = today
                }
            }
            
            HStack {
                
                Text(filter == "None" ? "Choose a habit" : filter)
                    .font(.system(size: 24, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading)
                
                Menu {
                    Button("None") { filter = "None" }
                    ForEach(habitTypes, id: \.self) { type in
                        Button(type.name) {
                            filter = type.name
                            scrollX = today
                        }
                    }
                } label: {
                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                        .labelStyle(TrailingIconLabelStyle())
                }
                .padding(.trailing, 20)
                .frame(maxWidth: .infinity, alignment: .trailing)
                
                
            }
            .padding(.top)
            
            if filter == "Smoking" {
                Text("Cigarettes")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .center)
                
                Chart {
                    ForEach(habits
                        .filter { $0.date <= today }, id: \.date) { habitInfo in
                            BarMark(x: .value("Day", habitInfo.date, unit: .day),
                                    y: .value("Smoking", habitInfo.smoking.cigarettes))
                            .foregroundStyle(Color.myRed.gradient)
                            .cornerRadius(5)
                    }
                }
                .padding()
                .frame(height: 180)
                .padding(.bottom, 20)
                .chartXScale(domain: domainStart...(Calendar.current.date(byAdding: .day, value: 1, to: today)!))
                .chartScrollableAxes(.horizontal)
                .chartScrollPosition(x: $scrollX)
                .chartXVisibleDomain(length: range.length)
                .onAppear { scrollX = today }
                .opacity(filter == "None" ? 0 : 1)
                
                
                Text("Puffs")
                    .font(.system(size: 16, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .center)
                
                Chart {
                    ForEach(habits
                        .filter { $0.date <= today }, id: \.date) { habitInfo in
                            BarMark(x: .value("Day", habitInfo.date, unit: .day),
                                    y: .value("Smoking", habitInfo.smoking.puffs))
                            .foregroundStyle(Color.myRed.gradient)
                            .cornerRadius(5)
                    }
                }
                .padding()
                .frame(height: 180)
                .chartXScale(domain: domainStart...(Calendar.current.date(byAdding: .day, value: 1, to: today)!))
                .chartScrollableAxes(.horizontal)
                .chartScrollPosition(x: $scrollX)
                .chartXVisibleDomain(length: range.length)
                .onAppear { scrollX = today }
                .opacity(filter == "None" ? 0 : 1)
            } else {
                Chart {
                    ForEach(habits
                        .filter { $0.date <= today }, id: \.date) { habitInfo in
                            if filter == "Drinking" {
                                BarMark(x: .value("Day", habitInfo.date, unit: .day),
                                        y: .value("Smoking", habitInfo.alcohol.count))
                                .foregroundStyle(Color.myRed.gradient)
                                .cornerRadius(5)
                            } else if filter != "None" {
                                if let habitRecord = habitInfo.habits.first(where: { $0.type == filter }) {
                                    BarMark(x: .value("Day", habitInfo.date, unit: .day),
                                            y: .value(filter, habitRecord.count))
                                    .foregroundStyle(Color.myRed.gradient)
                                    .cornerRadius(5)
                                }
                            }
                        }
                }
                .padding()
                .frame(height: 180)
                .chartXScale(domain: domainStart...(Calendar.current.date(byAdding: .day, value: 1, to: today)!))
                .chartScrollableAxes(.horizontal)
                .chartScrollPosition(x: $scrollX)
                .chartXVisibleDomain(length: range.length)
                .onAppear { scrollX = today }
                .opacity(filter == "None" ? 0 : 1)
            }
        }
        .frame(maxHeight: .infinity, alignment: .top)
    }
}

struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack {
            configuration.title
            configuration.icon
        }
    }
}

enum StatsRange: String, CaseIterable, Identifiable {
    case week = "Week"
    case month = "Month"
    case threeMonths = "3 Months"

    var id: String { rawValue }

    var length: TimeInterval {
        switch self {
        case .week:        return 7  * 24 * 60 * 60
        case .month:       return 30 * 24 * 60 * 60
        case .threeMonths: return 90 * 24 * 60 * 60
        }
    }
}

#Preview {
    StatisticsS()
}
