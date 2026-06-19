import Foundation
import Observation

@Observable
final class BudgetStore {
    var budget: Budget? = nil
    var expenses: [Expense] = []

    init() {
        load()
        NSUbiquitousKeyValueStore.default.synchronize()
        NotificationCenter.default.addObserver(
            forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
            object: NSUbiquitousKeyValueStore.default,
            queue: .main
        ) { [weak self] _ in
            self?.load()
        }
    }

    // MARK: - Computed: Calendar helpers

    private(set) var currentDay: Date = Calendar.current.startOfDay(for: Date())
    private var today: Date { currentDay }
    private var calendar: Calendar { Calendar.current }

    func refreshCurrentDayIfNeeded() {
        let startOfToday = Calendar.current.startOfDay(for: Date())
        if !Calendar.current.isDate(currentDay, inSameDayAs: startOfToday) {
            currentDay = startOfToday
        }
    }

    var daysInMonth: Int {
        calendar.range(of: .day, in: .month, for: today)?.count ?? 30
    }

    var daysRemaining: Int {
        guard let range = calendar.range(of: .day, in: .month, for: today),
              let todayDay = calendar.dateComponents([.day], from: today).day else { return 1 }
        return range.count - todayDay + 1
    }

    private func daysRemainingFrom(_ date: Date) -> Int {
        guard let range = calendar.range(of: .day, in: .month, for: date),
              let startDay = calendar.dateComponents([.day], from: date).day else { return 1 }
        return range.count - startDay + 1
    }

    // MARK: - Computed: Budget logic

    var initialPeriodBudget: Double {
        guard let budget else { return 0 }
        let startDaysRemaining = daysRemainingFrom(budget.startDate)
        return budget.monthlyAmount * (Double(startDaysRemaining) / Double(daysInMonth))
    }

    var totalSpentThisPeriod: Double {
        guard let budget else { return 0 }
        let periodStart = calendar.startOfDay(for: budget.startDate)
        let currentComponents = calendar.dateComponents([.year, .month], from: today)
        return expenses
            .filter {
                let c = calendar.dateComponents([.year, .month], from: $0.date)
                guard c.year == currentComponents.year && c.month == currentComponents.month else { return false }
                return $0.date >= periodStart
            }
            .reduce(0) { $0 + $1.amount }
    }

    var remainingBudget: Double {
        initialPeriodBudget - totalSpentThisPeriod
    }

    var dailyAllowance: Double {
        guard daysRemaining > 0 else { return 0 }
        return remainingBudget / Double(daysRemaining)
    }

    var spentToday: Double {
        expenses
            .filter { calendar.isDateInToday($0.date) }
            .reduce(0) { $0 + $1.amount }
    }

    var remainingToday: Double {
        dailyAllowance - spentToday
    }

    var gaugeRatio: Double {
        guard dailyAllowance > 0 else { return 0 }
        return spentToday / dailyAllowance
    }

    var todayExpenses: [Expense] {
        expenses
            .filter { calendar.isDateInToday($0.date) }
            .sorted { $0.date > $1.date }
    }

    func expenses(for date: Date) -> [Expense] {
        expenses
            .filter { calendar.isDate($0.date, inSameDayAs: date) }
            .sorted { $0.date > $1.date }
    }

    func spent(on date: Date) -> Double {
        expenses(for: date).reduce(0) { $0 + $1.amount }
    }

    // MARK: - Mutations

    func saveBudget(monthlyAmount: Double, currencyCode: String) {
        budget = Budget(monthlyAmount: monthlyAmount, currencyCode: currencyCode, startDate: Date())
        save()
    }

    func addExpense(amount: Double, note: String, date: Date = Date()) {
        expenses.append(Expense(id: UUID(), amount: amount, note: note, date: date))
        save()
    }

    func updateExpense(_ expense: Expense, amount: Double, note: String) {
        guard let index = expenses.firstIndex(where: { $0.id == expense.id }) else { return }
        expenses[index].amount = amount
        expenses[index].note = note
        save()
    }

    func deleteExpense(_ expense: Expense) {
        expenses.removeAll { $0.id == expense.id }
        save()
    }

    // MARK: - Formatting

    func formatted(_ amount: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = budget?.currencyCode ?? "USD"
        return formatter.string(from: NSNumber(value: amount)) ?? String(format: "%.2f", amount)
    }

    // MARK: - Persistence

    private let kv = NSUbiquitousKeyValueStore.default

    private func load() {
        if let data = kv.data(forKey: "budget"),
           let decoded = try? JSONDecoder().decode(Budget.self, from: data) {
            budget = decoded
        }
        if let data = kv.data(forKey: "expenses"),
           let decoded = try? JSONDecoder().decode([Expense].self, from: data) {
            expenses = decoded
        }
    }

    private func save() {
        if let budget, let data = try? JSONEncoder().encode(budget) {
            kv.set(data, forKey: "budget")
        }
        if let data = try? JSONEncoder().encode(expenses) {
            kv.set(data, forKey: "expenses")
        }
        kv.synchronize()
    }
}
