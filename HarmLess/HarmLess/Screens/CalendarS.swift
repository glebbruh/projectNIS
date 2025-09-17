//
//  CalendarS.swift
//  HarmLess
//


import SwiftUI
import SwiftData

struct CalendarS: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \HabitsDateInfo.date, order: .forward) var habits: [HabitsDateInfo]
    @Query var habitTypes : [Habit]
    
    @State private var currentDate = Date().onlyDate!
    @State private var filter = "All"
    
    let calendar = Calendar.current
    let dateFormatter = DateFormatter()
    private let daysOfWeek = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    
    var body: some View {
        VStack() {
            Menu {
                Button("All") { filter = "All" }
                ForEach(habitTypes, id: \.self) { type in
                    Button(type.name) { filter = type.name }
                }
            } label: {
                Label("Filter: \(filter)", systemImage: "line.3.horizontal.decrease.circle")
            }
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .trailing)
            
            Text(yearString())
                .font(.system(size: 16))
            
            HStack {
                Button(action: { changeMonth(by: -1) }) {
                    Image(systemName: "chevron.left")
                }
                
                Spacer()
                
                Text(monthString())
                    .font(.title2)
                    .bold()
                
                Spacer()
                
                Button(action: { changeMonth(by: 1) }) {
                    Image(systemName: "chevron.right")
                }
            }
            .padding(.bottom)
            
            HStack {
                ForEach(daysOfWeek, id: \.self) { day in
                    Text(day)
                        .font(.headline)
                        .frame(maxWidth: .infinity, alignment: .center)
                }
            }
            
            
            generateCalendar(for: currentDate)
                .gesture(
                    DragGesture()
                        .onEnded { value in
                            if value.translation.width < -75 {
                                changeMonth(by: 1)
                            }
                            else if value.translation.width > 75 {
                                changeMonth(by: -1)
                            }
                        }
                )
            
            
            Spacer()
        
        }
        .padding(.horizontal)
        .padding(.top, 40)
        .onAppear {
            if habits.first(where: { $0.date == currentDate }) == nil {
                createDay()
            }
            print(currentDate)
        }
    }
    
    
    
    private func yearString() -> String {
        dateFormatter.dateFormat = "yyyy"
        return dateFormatter.string(from: currentDate)
    }
    
    private func monthString() -> String {
        dateFormatter.dateFormat = "MMMM"
        return dateFormatter.string(from: currentDate)
    }
    
    private func extractDays() -> [Date?] {
        let range = calendar.range(of: .day, in: .month, for: currentDate)!
        let firstWeekday = calendar.component(.weekday, from: calendar.date(from: calendar.dateComponents([.year, .month], from: currentDate))!) - 2
        
        var days: [Date?] = Array(repeating: nil, count: firstWeekday == -1 ? 6 : firstWeekday)
        
        let comps = calendar.dateComponents([.year, .month], from: currentDate)
        let start = calendar.date(from: DateComponents(year: comps.year, month: comps.month, day: 1, hour: 12))
        let daysCount = range.count
        for i in 0..<daysCount {
            let d = calendar.date(byAdding: .day, value: i, to: start!)!
            days.append(calendar.startOfDay(for: d))
        }
        
        return days
    }
    
    @ViewBuilder
    private func generateCalendar(for date: Date) -> some View {
        let days = extractDays()
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 7), spacing: 10) {
            ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                if let day = day {
                    dayView(for: day.onlyDate!)
                } else {
                    Rectangle()
                        .foregroundColor(.clear)
                        .frame(height: 40)
                }
            }
        }
        .padding(.top, 8)
    }
    
    private func changeMonth(by value: Int) {
                
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentDate = calendar.date(byAdding: .month, value: value, to: currentDate)!
        }
    }
    
    private func previousMonth() -> Date {
        calendar.date(byAdding: .month, value: -1, to: currentDate) ?? currentDate
    }
    
    private func nextMonth() -> Date {
        calendar.date(byAdding: .month, value: 1, to: currentDate) ?? currentDate
    }
    
    @ViewBuilder
    private func dayView(for date: Date) -> some View {
        let isToday = calendar.isDate(date, inSameDayAs: Date())
//        let hasHabit = habits.contains(where: { calendar.isDate($0.date, inSameDayAs: date) })
        
        var hasHabit: Bool {
            if let dayInfo = habits.first(where: { calendar.isDate($0.date, inSameDayAs: date) }) {
                if filter == "All" {
                    return !dayInfo.habits.isEmpty || dayInfo.alcohol.count > 0 || dayInfo.smoking.count > 0
                } else if filter == "Drinking" {
                    return dayInfo.alcohol.count > 0
                } else if filter == "Smoking" {
                    return dayInfo.smoking.count > 0
                } else {
                    return dayInfo.habits.contains(where: { $0.type == filter && $0.count > 0 })
                }
            }
            return false
        }
        
        
        NavigationLink(destination: DayInfoS(date: date)) {
            
            VStack {
                Circle()
                    .stroke(.black, lineWidth: 1)
                    .fill(hasHabit ? Color.myRed : Color.clear) // todo
                    .frame(width: 35, height: 35)
                    .padding(.bottom, -3)
                
                Text("\(calendar.component(.day, from: date))")
                    .font(.system(size: 16))
                    .frame(width: 35, height: 20)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .foregroundColor(isToday ? Color.myGreen : Color.clear)
                    )
                    .foregroundColor(isToday ? .white : .black)
            }
            .padding(.bottom, 10)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private func createDay() {
        let day = HabitsDateInfo(date: currentDate)
        context.insert(day)
        try? context.save()
    }
    
    
}

extension Date {
    var onlyDate: Date? {
        get {
            let calender = Calendar.current
            let dateComponents = calender.dateComponents([.year, .month, .day], from: self)
            return calender.date(from: dateComponents)
        }
    }

}

#Preview {
    NavigationStack {
        CalendarS()
            .modelContainer(for: [HabitsDateInfo.self, Habit.self])
    }
}
