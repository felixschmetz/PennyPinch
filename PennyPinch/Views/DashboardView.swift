import SwiftUI

struct DashboardView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var showAddExpense = false
    @State private var showSettings = false
    @State private var selectedDate: Date = .now
    @State private var expenseToEdit: Expense? = nil

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {

                    // Gauge
                    GaugeRingView(
                        ratio: store.gaugeRatio,
                        remainingFormatted: store.formatted(abs(store.remainingToday)),
                        labelText: store.remainingToday >= 0 ? "left today" : "over budget"
                    )
                    .padding(.top, 8)

                    // Stats grid: 2×2 with hair-line separators, no card
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            summaryCell(title: "Daily Budget", value: store.formatted(store.dailyAllowance))
                            Rectangle().fill(Sol.base02).frame(width: 1, height: 36)
                            summaryCell(title: "Spent Today", value: store.formatted(store.spentToday))
                        }
                        Rectangle().fill(Sol.base02).frame(height: 1)
                        HStack(spacing: 0) {
                            summaryCell(title: "Month Budget", value: store.formatted(store.budget?.monthlyAmount ?? 0))
                            Rectangle().fill(Sol.base02).frame(width: 1, height: 36)
                            summaryCell(
                                title: "Remaining",
                                value: store.formatted(store.remainingBudget),
                                valueColor: store.remainingBudget >= 0 ? Sol.base1 : Sol.red
                            )
                        }
                    }
                    .padding(.horizontal)

                    // Expenses with day navigation
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Button {
                                selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate)!
                            } label: {
                                Image(systemName: "chevron.left")
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Sol.cyan)
                            }
                            .disabled({
                                guard let startDate = store.budget?.startDate else { return true }
                                return Calendar.current.compare(selectedDate, to: startDate, toGranularity: .day) != .orderedDescending
                            }())

                            Spacer()

                            Text(Calendar.current.isDateInToday(selectedDate)
                                 ? "Today's Expenses"
                                 : selectedDate.formatted(.dateTime.weekday(.wide).month().day()))
                                .font(.headline)
                                .foregroundStyle(Sol.base1)

                            Spacer()

                            Button {
                                selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate)!
                            } label: {
                                Image(systemName: "chevron.right")
                                    .fontWeight(.semibold)
                                    .foregroundStyle(Sol.cyan)
                            }
                            .disabled(Calendar.current.isDateInToday(selectedDate))
                        }
                        .padding(.horizontal)

                        let dayExpenses = store.expenses(for: selectedDate)
                        if dayExpenses.isEmpty {
                            Text(Calendar.current.isDateInToday(selectedDate) ? "No expenses yet today." : "No expenses on this day.")
                                .font(.subheadline)
                                .foregroundStyle(Sol.base01)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 24)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(dayExpenses) { expense in
                                    ExpenseRowView(expense: expense, formatted: store.formatted)
                                        .padding(.horizontal)
                                        .padding(.vertical, 10)
                                        .contentShape(Rectangle())
                                        .onTapGesture { expenseToEdit = expense }
                                    if expense.id != dayExpenses.last?.id {
                                        Rectangle()
                                            .fill(Sol.base02)
                                            .frame(height: 1)
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, 32)
            }
            .background(Sol.base03)
            .toolbarBackground(Sol.base03, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Text("PennyPinch")
                            .font(.headline)
                            .foregroundStyle(Sol.base1)
                        Text(store.currentDay, format: .dateTime.weekday(.wide).month(.wide).day())
                            .font(.caption)
                            .foregroundStyle(Sol.base01)
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                            .foregroundStyle(Sol.cyan)
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddExpense = true
                    } label: {
                        Image(systemName: "plus")
                            .foregroundStyle(Sol.cyan)
                    }
                }
            }
            .onChange(of: scenePhase) { _, newPhase in
                if newPhase == .active {
                    store.refreshCurrentDayIfNeeded()
                    if !Calendar.current.isDateInToday(selectedDate) {
                        selectedDate = .now
                    }
                }
            }
            .sheet(isPresented: $showAddExpense) {
                AddExpenseView(targetDate: selectedDate)
                    .presentationDetents([.medium])
                    .presentationBackground(Sol.base03)
            }
            .sheet(item: $expenseToEdit) { expense in
                AddExpenseView(expenseToEdit: expense)
                    .presentationDetents([.medium])
                    .presentationBackground(Sol.base03)
            }
            .sheet(isPresented: $showSettings) {
                SetupView(onCancel: { showSettings = false })
                    .presentationBackground(Sol.base03)
            }
        }
    }

    @ViewBuilder
    private func summaryCell(title: String, value: String, valueColor: Color = Sol.base1) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Sol.base01)
                .textCase(.uppercase)
            Text(value)
                .font(.headline)
                .foregroundStyle(valueColor)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
    }
}

#Preview {
    let store = BudgetStore()
    DashboardView()
        .environment(store)
        .preferredColorScheme(.dark)
}
