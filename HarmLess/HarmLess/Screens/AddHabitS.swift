//
//  AddHabitS.swift
//  HarmLess
//

import SwiftUI
import SwiftData


struct AddHabitS: View {
    @Environment(\.modelContext) private var context
    @Query var habitTypes : [Habit]
    @Query(sort: \HabitsDateInfo.date, order: .forward) var habits: [HabitsDateInfo]
//    var habitTypes : [Habit] = [Habit("Smoking"), Habit("Drinking")]
    
    @State private var selectedButton: String = ""
    @State private var isAddingCustomHabit = false
    @State private var newHabitName = ""
    private var currentDate: Date = Date().onlyDate!
    
    @State private var cigaretteCount = ""
    @State private var puffCount = ""
    
    @State private var drinkName = ""
    @State private var drinkVolume = ""
    @State private var alcoholPercentage = ""
    
    @State private var customHabitValue = ""
    
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Choose a habit")
                .font(.system(size: 24, weight: .bold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top)
                .padding(.horizontal)
            
            // выбор типа привычки
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 18) {
                    ForEach(habitTypes) { button in
                        Text(button.name)
                            .foregroundColor(.black)
                            .padding(12)
                            .frame(height: 40)
                            .background(selectedButton == button.name ? Color(white: 0.7) : Color.clear)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .overlay(RoundedRectangle(cornerRadius: 15)
                                .stroke(.black, lineWidth: 1.5))
                            .onTapGesture {
                                selectedButton = button.name
                                // todo
                            }
                            .padding(.vertical)
                        
                    }
                    Image(systemName: "plus")
                        .foregroundColor(.black)
                        .padding(12)
                        .frame(height: 40)
                        .background(selectedButton == "AddNewHabit" ? Color(white: 0.7) : Color.clear)
                        .clipShape(RoundedRectangle(cornerRadius: 15))
                        .overlay(RoundedRectangle(cornerRadius: 15)
                            .stroke(.black, lineWidth: 1.5))
                        .onTapGesture {
                            selectedButton = "AddNewHabit"
                        }
                        .padding(.vertical)
                    
                    
                    
                }
                .padding(.horizontal)
                
            }
            .frame(height: 60)
            
            Divider()
                .background(.gray)
                .padding(.horizontal)
                .padding(.top, 5)
            
            if selectedButton == "AddNewHabit" {
                addNewHabitInput()
            } else if selectedButton == "Smoking" {
                smokingInput()
            } else if selectedButton == "Drinking" {
                drinkingInput()
            } else if selectedButton != "AddNewHabit", !selectedButton.isEmpty {
                justInput()
            }
            
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .onAppear() {
            AddDefaultHabits()
        }
    }
    
    private func AddDefaultHabits() {
        if habitTypes.isEmpty {
            let smoking = Habit("Smoking")
            let drinking = Habit("Drinking")
            
            context.insert(smoking)
            context.insert(drinking)
            try? context.save()
        }
    }
    
    @ViewBuilder
    private func addNewHabitInput() -> some View {
        VStack(spacing: 12) {
            TextField("New habit name", text: $newHabitName)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 12)
            
            Button("Add Habit") {
                guard !newHabitName.isEmpty else { return }
                
                let newHabit = Habit(newHabitName)
                context.insert(newHabit)
                try? context.save()
                
                newHabitName = ""
                selectedButton = ""
            }
            .frame(width: 120, height: 40)
            .foregroundColor(.white)
            .background(Color.black)
            .cornerRadius(12)
        }
        .padding(.top, 12)
    }
    
    @ViewBuilder
    func smokingInput() -> some View {
        VStack(spacing: 12) {
            
            TextField("Number of cigarettes", text: $cigaretteCount)
                .keyboardType(.numberPad)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 12)
            
            
            TextField("Number of puffs", text: $puffCount)
                .keyboardType(.numberPad)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 12)
            
            Button("Add") {
                if let currentHabitInfo = habits.first(where: { $0.date ==  currentDate}) {
                    currentHabitInfo.smoking.AddCigarettes(Int(cigaretteCount) ?? 0)
                    currentHabitInfo.smoking.AddPuffs(Int(puffCount) ?? 0)
                }
                cigaretteCount = ""
                puffCount = ""
                selectedButton = ""
            }
            .frame(width: 75, height: 40)
            .foregroundColor(.white)
            .background(Color.black)
            .cornerRadius(12)
        }
        .padding(.top, 12)
    }
    
    @ViewBuilder
    private func drinkingInput() -> some View {
        VStack(spacing: 12) {
            TextField("Name of the drink", text: $drinkName)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 12)
            
            TextField("Drink volume (ml)", text: $drinkVolume)
                .keyboardType(.decimalPad)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 12)
            
            TextField("Alcohol percentage", text: $alcoholPercentage)
                .keyboardType(.decimalPad)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 12)
            
            Button("Add") {
                if drinkName != "" && drinkVolume != "" && alcoholPercentage != "" {
                    if let currentHabitInfo = habits.first(where: { $0.date ==  currentDate}) {
                        currentHabitInfo.alcohol.AddDrink(name: drinkName, percentage: Double(alcoholPercentage.replacingOccurrences(of: ",", with: "."))!, volume: Double(drinkVolume.replacingOccurrences(of: ",", with: "."))!)
                    }
                }
                drinkName = ""
                drinkVolume = ""
                alcoholPercentage = ""
                selectedButton = ""
            }
            .frame(width: 75, height: 40)
            .foregroundColor(.white)
            .background(Color.black)
            .cornerRadius(12)
        }
        .padding(.top, 12)
    }
    
    @ViewBuilder
    private func justInput() -> some View {
        VStack(spacing: 12) {
            TextField("Value", text: $customHabitValue)
                .keyboardType(.decimalPad)
                .textFieldStyle(OutlinedTextFieldStyle())
                .padding(.horizontal, 30)
                .padding(.bottom, 12)
            
            Button("Add") {
                if let currentHabitInfo = habits.first(where: { $0.date ==  currentDate}) {
                    if let currentHabit = currentHabitInfo.habits.first(where: { $0.type == selectedButton }) {
                        currentHabit.count += Double(customHabitValue.replacingOccurrences(of: ",", with: ".")) ?? 0
                    }
                    else {
                        let newHabit = HabitsRecord(type: selectedButton, count: Double(customHabitValue.replacingOccurrences(of: ",", with: ".")) ?? 0)
                        currentHabitInfo.habits.append(newHabit)
                    }
                }
                // надо сохранять?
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



struct OutlinedTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<Self._Label>) -> some View {
        configuration
            .padding(7)
            .overlay {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(.gray, lineWidth: 1)
            }
    }
}

#Preview {
    AddHabitS()
        .modelContainer(for: [HabitsDateInfo.self, Habit.self])
}
