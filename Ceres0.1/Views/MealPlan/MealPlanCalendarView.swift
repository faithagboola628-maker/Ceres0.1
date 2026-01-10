////
////  MealPlanCalendarView.swift
////  Ceres0.1
////
////  Created by Faith Agboola on 10/10/25.
////
//
//import SwiftUI
//
//struct MealPlanCalendarView: View {
//    let plan: MealPlan
//    
//    @State private var displayedMonth: Date
//    @State private var selectedDate: Date
//    
//    private let calendar = Calendar.current
//    private let orderedMeals: [(key: String, title: String)] = [
//        ("breakfast", "Breakfast"),
//        ("lunch", "Lunch"),
//        ("dinner", "Dinner")
//    ]
//    
//    init(plan: MealPlan) {
//        self.plan = plan
//        let calendar = Calendar.current
//        let normalizedStart = calendar.startOfDay(for: plan.startDate)
//        _displayedMonth = State(initialValue: calendar.firstDayOfMonth(for: normalizedStart))
//        _selectedDate = State(initialValue: normalizedStart)
//    }
//    
//    private var monthTitle: String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "MMMM yyyy"
//        return formatter.string(from: displayedMonth)
//    }
//    
//    private var minMonth: Date {
//        calendar.firstDayOfMonth(for: plan.startDate)
//    }
//    
//    private var maxMonth: Date {
//        calendar.firstDayOfMonth(for: plan.endDate)
//    }
//    
//    private var canMoveBackward: Bool {
//        calendar.compare(displayedMonth, to: minMonth, toGranularity: .month) == .orderedDescending
//    }
//    
//    private var canMoveForward: Bool {
//        calendar.compare(displayedMonth, to: maxMonth, toGranularity: .month) == .orderedAscending
//    }
//    
//    private var mealsByDate: [Date: [String: Recipe?]] {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "EEEE, MMM d"
//        formatter.locale = Locale(identifier: "en_US_POSIX")
//        return plan.meals.reduce(into: [:]) { partialResult, entry in
//            if let date = formatter.date(from: entry.key) {
//                partialResult[calendar.startOfDay(for: date)] = entry.value
//            }
//        }
//    }
//    
//    private var selectedMeals: [String: Recipe?] {
//        mealsByDate[calendar.startOfDay(for: selectedDate)] ?? [:]
//    }
//    
//    private var calendarDays: [Date?] {
//        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
//              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth)) else {
//            return []
//        }
//        
//        let firstWeekday = calendar.component(.weekday, from: firstDay)
//        let offset = (firstWeekday - calendar.firstWeekday + 7) % 7
//        
//        var days: [Date?] = Array(repeating: nil, count: offset)
//        
//        for day in range {
//            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
//                days.append(date)
//            }
//        }
//        
//        while days.count % 7 != 0 {
//            days.append(nil)
//        }
//        
//        return days
//    }
//    
//    var body: some View {
//        VStack(alignment: .leading, spacing: 16) {
//            header
//            weekdayHeader
//            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 7), spacing: 8) {
//                ForEach(calendarDays, id: \.self) { date in
//                    CalendarDayButton(
//                        date: date,
//                        isSelected: calendar.isDate(date ?? Date.distantPast, inSameDayAs: selectedDate),
//                        isWithinRange: date.map { $0 >= plan.startDate && $0 <= plan.endDate } ?? false,
//                        hasMealsPlanned: date.map { mealsByDate[calendar.startOfDay(for: $0)]?.values.contains(where: { $0 != nil }) ?? false } ?? false,
//                        onTap: { tappedDate in
//                            guard let tappedDate else { return }
//                            guard tappedDate >= plan.startDate && tappedDate <= plan.endDate else { return }
//                            withAnimation(.easeInOut) {
//                                selectedDate = tappedDate
//                            }
//                        }
//                    )
//                }
//            }
//            
//            SelectedDayMealSummary(
//                date: selectedDate,
//                meals: selectedMeals,
//                orderedMeals: orderedMeals
//            )
//        }
//        .padding(20)
//        .background(AppColors.secondaryBackground.opacity(0.12))
//        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
//        .onChange(of: selectedDate) { newValue in
//            let month = calendar.firstDayOfMonth(for: newValue)
//            if month != displayedMonth {
//                displayedMonth = month
//            }
//        }
//    }
//    
//    private var header: some View {
//            HStack {
//                VStack(alignment: .leading, spacing: 4) {
//                Text("Calendar")
//                    .font(AppFonts.title)
//                    .foregroundColor(AppColors.titleText)
//                Text(monthTitle)
//                    .font(AppFonts.callout)
//                    .foregroundColor(AppColors.secondaryText)
//                }
//                
//                Spacer()
//                
//            Button(action: {
//                guard canMoveBackward,
//                      let previous = calendar.date(byAdding: .month, value: -1, to: displayedMonth) else { return }
//                withAnimation(.spring(response: 0.3)) {
//                    displayedMonth = previous
//                }
//            }) {
//                Image(systemName: "chevron.left")
//                    .foregroundColor(canMoveBackward ? AppColors.primary : AppColors.secondaryText)
//                    .padding(8)
//                    .background(AppColors.primary.opacity(canMoveBackward ? 0.12 : 0.05))
//                    .clipShape(Circle())
//            }
//            .disabled(!canMoveBackward)
//            
//            Button(action: {
//                guard canMoveForward,
//                      let next = calendar.date(byAdding: .month, value: 1, to: displayedMonth) else { return }
//                withAnimation(.spring(response: 0.3)) {
//                    displayedMonth = next
//                }
//            }) {
//                Image(systemName: "chevron.right")
//                    .foregroundColor(canMoveForward ? AppColors.primary : AppColors.secondaryText)
//                    .padding(8)
//                    .background(AppColors.primary.opacity(canMoveForward ? 0.12 : 0.05))
//                    .clipShape(Circle())
//            }
//            .disabled(!canMoveForward)
//        }
//    }
//    
//    private var weekdayHeader: some View {
//        let symbols = calendar.veryShortWeekdaySymbols
//        return HStack {
//            ForEach(0..<symbols.count, id: \.self) { index in
//                Text(symbols[(index + calendar.firstWeekday - 1) % symbols.count])
//                    .font(AppFonts.caption)
//                    .foregroundColor(AppColors.secondaryText)
//                    .frame(maxWidth: .infinity)
//            }
//        }
//    }
//}
//
//private struct CalendarDayButton: View {
//    let date: Date?
//    let isSelected: Bool
//    let isWithinRange: Bool
//    let hasMealsPlanned: Bool
//    let onTap: (Date?) -> Void
//    
//    private var dayString: String {
//        guard let date else { return "" }
//        let formatter = DateFormatter()
//        formatter.dateFormat = "d"
//        return formatter.string(from: date)
//    }
//    
//    var body: some View {
//        Button {
//            onTap(date)
//        } label: {
//            VStack(spacing: 4) {
//                Text(dayString)
//                    .font(AppFonts.body)
//                    .fontWeight(.medium)
//                    .frame(maxWidth: .infinity)
//                    .foregroundColor(foregroundColor)
//                    .padding(6)
//                    .background(
//                        Circle()
//                            .fill(isSelected ? AppColors.primary : Color.clear)
//                    )
//                
//                Circle()
//                    .fill(AppColors.primary)
//                    .frame(width: 6, height: 6)
//                    .opacity(hasMealsPlanned ? 1 : 0)
//            }
//            .frame(height: 44)
//            .frame(maxWidth: .infinity)
//            .background(
//                RoundedRectangle(cornerRadius: 12)
//                    .fill(AppColors.secondaryBackground.opacity(isSelected ? 0.2 : 0.08))
//            )
//        }
//        .buttonStyle(.plain)
//        .disabled(!isWithinRange || date == nil)
//        .opacity(date == nil ? 0 : (isWithinRange ? 1 : 0.35))
//    }
//    
//    private var foregroundColor: Color {
//        if isSelected {
//            return .white
//        } else if isWithinRange {
//            return AppColors.text
//        } else {
//            return AppColors.secondaryText
//        }
//    }
//}
//
//private struct SelectedDayMealSummary: View {
//    let date: Date
//    let meals: [String: Recipe?]
//    let orderedMeals: [(key: String, title: String)]
//    
//    private var dayTitle: String {
//        let formatter = DateFormatter()
//        formatter.dateFormat = "EEEE, MMM d"
//        return formatter.string(from: date)
//    }
//    
//    var body: some View {
//                    VStack(alignment: .leading, spacing: 12) {
//            HStack(alignment: .firstTextBaseline, spacing: 8) {
//                Text(dayTitle)
//                    .font(AppFonts.headline)
//                    .foregroundColor(AppColors.text)
//                if meals.values.contains(where: { $0 != nil }) {
//                    Text("Planned")
//                        .font(AppFonts.caption)
//                        .padding(.horizontal, 10)
//                        .padding(.vertical, 4)
//                        .background(AppColors.primary.opacity(0.15))
//                        .clipShape(Capsule())
//                        .foregroundColor(AppColors.primary)
//                }
//            }
//            
//            VStack(spacing: 12) {
//                ForEach(orderedMeals, id: \.key) { meal in
//                    CalendarMealRow(
//                        title: meal.title,
//                        recipe: meals[meal.key] ?? nil
//                    )
//                }
//            }
//            .padding(16)
//            .background(Color.white)
//            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
//            .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
//        }
//        .padding(.top, 4)
//    }
//}
//
//private struct CalendarMealRow: View {
//    let title: String
//    let recipe: Recipe?
//    
//    var body: some View {
//        HStack(alignment: .center, spacing: 12) {
//            VStack(alignment: .leading, spacing: 4) {
//                Text(title.uppercased())
//                    .font(AppFonts.caption)
//                    .foregroundColor(AppColors.secondaryText)
//                
//                if let recipe {
//                    Text(recipe.name)
//                        .font(AppFonts.body)
//                        .foregroundColor(AppColors.text)
//                    
//                    HStack(spacing: 12) {
//                        Label("\(recipe.cookingTime) min", systemImage: "clock")
//                        Label("\(recipe.nutrition.calories) cal", systemImage: "flame")
//                    }
//                    .font(AppFonts.caption)
//                    .foregroundColor(AppColors.secondaryText)
//                } else {
//                    Text("No recipe yet")
//                        .font(AppFonts.body)
//                        .foregroundColor(AppColors.secondaryText)
//                }
//                }
//                
//                Spacer()
//                
//            if let recipe {
//                NavigationLink(destination: RecipeDetailView(recipe: recipe)) {
//                Image(systemName: "chevron.right")
//                        .foregroundColor(AppColors.primary)
//                        .padding(8)
//                        .background(AppColors.primary.opacity(0.12))
//                        .clipShape(Circle())
//                }
//                .buttonStyle(.plain)
//            } else {
//                Image(systemName: "calendar.badge.exclamationmark")
//                    .foregroundColor(AppColors.secondaryText.opacity(0.7))
//            }
//        }
//        .padding(.vertical, 8)
//    }
//}
//
//extension Calendar {
//    func firstDayOfMonth(for date: Date) -> Date {
//        let components = dateComponents([.year, .month], from: date)
//        return self.date(from: components) ?? date
//    }
//}
//
