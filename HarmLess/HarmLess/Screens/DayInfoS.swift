//
//  DayInfoS.swift
//  HarmLess
//

import Foundation
import SwiftUI
import SwiftData


struct DayInfoS: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \HabitsDateInfo.date, order: .forward) private var habitsDateInfo: [HabitsDateInfo]
    @Query var habitTypes : [Habit]
    
    private var currentDateInfo: HabitsDateInfo? {
        habitsDateInfo.first(where: { $0.date == selectedDate })
    }
    
    let dateFormatter = DateFormatter()
        
    private var selectedDate: Date
    
    
    @State private var editMode: Bool = false
    
    @State private var drinkName = ""
    @State private var drinkVolume = ""
    @State private var alcoholPercentage = ""
    
    @State private var selectedButton: String = ""
    @State private var customHabitValue = ""
    
    init(date: Date) {
        self.selectedDate = date
    }
    
    var body: some View {
        ScrollView {
            VStack {
                
                Text(formattedDate(selectedDate))
                    .font(.system(size: 28, weight: .bold))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.top)
                    .padding(.horizontal)
                
                Divider()
                    .background(.gray)
                    .padding(.horizontal)
                    .padding(.top, 5)
                
                if let day = currentDateInfo {
                    smokingView(day: day)
                }
                
                Divider()
                    .background(.gray)
                    .padding(.horizontal)
                    .padding(.top, 5)
                
                alcoholView()
                
                Divider()
                    .background(.gray)
                    .padding(.horizontal)
                    .padding(.top, 5)
                
                ForEach(habitsDateInfo.first(where: { $0.date == selectedDate })?.habits ?? [], id: \.self) { habit in
                    habitView(habit: habit)
                    
                    Divider()
                        .background(.gray)
                        .padding(.horizontal)
                        .padding(.top, 5)
                }
                
                if editMode {
                    ScrollView(.horizontal, showsIndicators: false) {
                        LazyHStack(alignment: .top, spacing: 18) {
                            ForEach(habitTypes.filter { $0.name != "Smoking" && $0.name != "Drinking" }) { button in
                                Text(button.name)
                                    .foregroundColor(.black)
                                    .padding(12)
                                    .frame(height: 40)
                                    .background(selectedButton == button.name ? Color(white: 0.7) : Color.clear)
                                    .clipShape(RoundedRectangle(cornerRadius: 15))
                                    .overlay(RoundedRectangle(cornerRadius: 15)
                                        .stroke(.black, lineWidth: 2))
                                    .onTapGesture {
                                        selectedButton = button.name
                                        // todo
                                    }
                                    .padding(.vertical)
                                
                            }
                            
                            
                            
                        }
                        .padding(.horizontal)
                        
                    }
                    .frame(height: 60)
                    
                    Divider()
                        .background(.gray)
                        .padding(.horizontal)
                        .padding(.top, 5)
                    
                    if !selectedButton.isEmpty {
                        justInput()
                        
                        
                        Divider()
                            .background(.gray)
                            .padding(.horizontal)
                            .padding(.top, 5)
                    }
                }
                
                Button("Delete Info") {
                    context.delete(currentDateInfo!)
                    try? context.save()
                    dismiss()
                }
                .foregroundStyle(.red)
                .padding(10)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .onAppear {
                if habitsDateInfo.first(where: { $0.date == selectedDate }) == nil {
                    createDay()
                }
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(editMode ? "Done" : "Edit") { editMode.toggle() }
                }
            }
        }
    }
    
    private func formattedDate(_ date: Date?) -> String {
        dateFormatter.dateFormat = "dd MMMM"
        return dateFormatter.string(from: selectedDate)
    }
    
    private func habitView(habit: HabitsRecord) -> some View {
        VStack(alignment: .leading) {
            Text(habit.type)
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top)
                .padding(.horizontal)
                .padding(.bottom, 10)
            
            HStack {
                blockView(habit: habit)
                    .frame(width: 150)
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
    
    private func smokingView(day: HabitsDateInfo) -> some View {
        @Bindable var day = day
        
        return VStack(alignment: .leading) {
            Text("Smoking")
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top)
                .padding(.horizontal)
                .padding(.bottom, 10)
            
            HStack {
//                blockView(name: "Cigarettes", amount: Double(currentDateInfo?.smoking.cigarettes ?? 0))
//                    .frame(width: 150)
                
//                blockView(name: "Puffs", amount: Double(currentDateInfo?.smoking.puffs ?? 0))
//                    .frame(width: 150)
                
                VStack {
                    Text("Cigarettes")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.bottom, 5)
                    
                    if (editMode) {
                        TextField("Cigarettes", value: $day.smoking.cigarettes, format: .number)
                            .keyboardType(.numberPad)
                            .textFieldStyle(OutlinedTextFieldStyle())
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 5)
                            .padding(.bottom, 5)
                            .onChange(of: day.smoking.cigarettes) {
                                day.smoking.UpdateCount()
                            }
                    }
                    else {
                        HStack {
                            Image(systemName: "minus")
                                .font(.system(size: 14, weight: .bold))
                                .frame(width: 30, height: 30)
                                .onTapGesture {
                                    guard let current = currentDateInfo?.smoking else { return }
                                    current.AddCigarettes(-1)
                                }
                            
                            Text("\(Double(currentDateInfo?.smoking.cigarettes ?? 0), specifier: "%.0f")")
                                .font(.system(size: 16))
                            
                            Image(systemName: "plus")
                                .font(.system(size: 14, weight: .bold))
                                .frame(width: 30, height: 30)
                                .onTapGesture {
                                    guard let current = currentDateInfo?.smoking else { return }
                                    current.AddCigarettes(1)
                                }
                        }
                    }
                }
                .padding()
                .frame(width: 150)
                
                VStack {
                    Text("Puffs")
                        .font(.system(size: 18, weight: .bold))
                        .padding(.bottom, 5)
                    
                    if (editMode) {
                        TextField("Puffs", value: $day.smoking.puffs, format: .number)
                            .keyboardType(.numberPad)
                            .textFieldStyle(OutlinedTextFieldStyle())
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 5)
                            .padding(.bottom, 5)
                            .onChange(of: day.smoking.puffs) {
                                day.smoking.UpdateCount()
                            }
                    }
                    else {
                        HStack {
                            Image(systemName: "minus")
                                .font(.system(size: 14, weight: .bold))
                                .frame(width: 30, height: 30)
                                .onTapGesture {
                                    guard let current = currentDateInfo?.smoking else { return }
                                    current.AddPuffs(-1)
                                }
                            
                            Text("\(Double(currentDateInfo?.smoking.puffs ?? 0), specifier: "%.0f")")
                                .font(.system(size: 16))
                            
                            Image(systemName: "plus")
                                .font(.system(size: 14, weight: .bold))
                                .frame(width: 30, height: 30)
                                .onTapGesture {
                                    guard let current = currentDateInfo?.smoking else { return }
                                    current.AddPuffs(1)
                                }
                        }
                    }
                }
                .padding()
                .frame(width: 150)
            }
            .frame(maxWidth: .infinity, alignment: .center)
        }
    }
    
    private func alcoholView() -> some View {
        VStack(alignment: .leading) {
            Text("Drinking")
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top)
                .padding(.horizontal)
                .padding(.bottom, 10)
            
//            drinkBlockView(drinkName: "Beer", drinkCount: 1, volume: 500)
//                .padding(.horizontal)
            
            if editMode {
                VStack(spacing: 12) {
                    TextField("Name of the drink", text: $drinkName)
                        .textFieldStyle(OutlinedTextFieldStyle())
                        .padding(.horizontal, 40)
                        .padding(.bottom, 12)
                    
                    TextField("Drink volume (ml)", text: $drinkVolume)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(OutlinedTextFieldStyle())
                        .padding(.horizontal, 40)
                        .padding(.bottom, 12)
                    
                    TextField("Alcohol percentage", text: $alcoholPercentage)
                        .keyboardType(.decimalPad)
                        .textFieldStyle(OutlinedTextFieldStyle())
                        .padding(.horizontal, 40)
                        .padding(.bottom, 12)
                    
                    Button("Add") {
                        if drinkName != "" && drinkVolume != "" && alcoholPercentage != "" {
                            if let currentHabitInfo = habitsDateInfo.first(where: { $0.date ==  currentDateInfo?.date}) {
                                currentHabitInfo.alcohol.AddDrink(name: drinkName, percentage: Double(alcoholPercentage.replacingOccurrences(of: ",", with: "."))!, volume: Double(drinkVolume.replacingOccurrences(of: ",", with: "."))!)
                            }
                        }
                        drinkName = ""
                        drinkVolume = ""
                        alcoholPercentage = ""
                    }
                    .frame(width: 75, height: 40)
                    .foregroundColor(.white)
                    .background(Color.black)
                    .cornerRadius(12)
                }
            }
            else {
                if let drinks = currentDateInfo?.alcohol.drinks {
                    if drinks.isEmpty {
                        Text("No data")
                            .font(.system(size: 18))
                            .foregroundStyle(.gray)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 10), count: 3), spacing: 10) {
                        
                        ForEach(drinks.sorted(by: { $0.name < $1.name })) { drink in
                            drinkBlockView(drinkName: drink.name, drinkCount: drink.count, volume: drink.volume)
                        }
                        .frame(height: 120)
                    }
                }
            }
        }
    }
    
    private func drinkBlockView(drinkName: String, drinkCount: Int, volume: Double) -> some View {
        VStack {
            Text(drinkName)
                .font(.system(size: 18, weight: .bold))
                .padding(.bottom, 5)
            
            Text("\(volume, specifier: "%.0f") ml")
                .font(.system(size: 14, weight: .thin))
                .padding(.bottom, 5)
            
            Divider()
                .background(.gray)
                .padding(.horizontal, 20)
                .padding(.bottom, 5)
            
            HStack {
                Image(systemName: "minus")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 24)
                    .onTapGesture {
                        guard let current = currentDateInfo?.alcohol.drinks.first(where: { $0.name == drinkName }) else { return }
                        currentDateInfo?.alcohol.DeleteDrink(name: drinkName, percentage: current.percentage, volume: current.volume)
                    }
                
                Text(String(drinkCount))
                    .font(.system(size: 18))
                
                Image(systemName: "plus")
                    .font(.system(size: 14, weight: .bold))
                    .frame(width: 24)
                    .onTapGesture {
                        guard let current = currentDateInfo?.alcohol.drinks.first(where: { $0.name == drinkName }) else { return }
                        currentDateInfo?.alcohol.AddDrink(name: drinkName, percentage: current.percentage, volume: current.volume)
                    }
                
                    
            }
        }
        .frame(width: 100, height: 120)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(.black, lineWidth: 2)
        )
        .padding()
    }
    
    
    private func blockView(habit: HabitsRecord) -> some View {
        @Bindable var habit = habit
        
        return VStack {
            Text("Value")
                .font(.system(size: 18, weight: .bold))
                .padding(.bottom, 5)
            
            if (editMode) {
                TextField("Value", value: $habit.count, format: .number)
                    .keyboardType(.numberPad)
                    .textFieldStyle(OutlinedTextFieldStyle())
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 5)
                    .padding(.bottom, 5)
            }
            else {
                Text("\(habit.count, specifier: "%.0f")")
                    .font(.system(size: 16))
            }
        }
        .padding()
    }
    
    private func createDay() {
        let day = HabitsDateInfo(date: selectedDate)
        context.insert(day)
        try? context.save()
    }
    
    @ViewBuilder
    private func justInput() -> some View {
        VStack(spacing: 12) {
            TextField("Value", text: $customHabitValue)
                .keyboardType(.decimalPad)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 40)
                .padding(.bottom, 12)
            
            Button("Add") {
                if let currentHabitInfo = currentDateInfo {
                    if let currentHabit = currentHabitInfo.habits.first(where: { $0.type == selectedButton }) {
                        currentHabit.count += Double(customHabitValue) ?? 0
                    }
                    else {
                        let newHabit = HabitsRecord(type: selectedButton, count: Double(customHabitValue) ?? 0)
                        currentHabitInfo.habits.append(newHabit)
                    }
                }
                customHabitValue = ""
                selectedButton = ""
            }
            .frame(width: 75, height: 40)
            .foregroundColor(.white)
            .background(Color.black)
            .cornerRadius(12)
        }
        .padding(.top, 12)
    }
}


    
#Preview {
    DayInfoS(date: Date().onlyDate!)
        .modelContainer(for: [HabitsDateInfo.self, Habit.self])
}

