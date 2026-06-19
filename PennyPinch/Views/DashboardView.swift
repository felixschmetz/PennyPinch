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
                VStack(spacing: 28) {

                    // Gauge
                    GaugeRingView(
                        ratio: store.gaugeRatio,
                        remainingFormatted: store.formatted(abs(store.remainingToday)),
                        labelText: store.remainingToday >= 0 ? "left today" : "over budget"
                    )
                    .padding(.top, 8)

                    // Summary row
                    HStack(spacing: 0) {
                        summaryCell(title: "Daily Budget", value: store.formatted(store.dailyAllowance))
                        Divider().frame(height: 40)
                        summaryCell(title: "Spent Today", value: store.formatted(store.spentToday))
                    }
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal)

                    // Monthly overview
                    HStack(spacing: 0) {
                        summaryCell(title: "Month Budget", value: store.formatted(store.budget?.monthlyAmount ?? 0))
                        Divider().frame(height: 40)
                        summaryCell(
                            title: "Remaining",
                            value: store.formatted(store.remainingBudget),
                            valueColor: store.remainingBudget >= 0 ? .primary : .red
                        )
                    }
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
                    .padding(.horizontal)

                    // Expenses with day navigation
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Button {
                                selectedDate = Calendar.current.date(byAdding: .day, value: -1, to: selectedDate)!
                            } label: {
                                Image(systemName: "chevron.left")
                                    .fontWeight(.semibold)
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

                            Spacer()

                            Button {
                                selectedDate = Calendar.current.date(byAdding: .day, value: 1, to: selectedDate)!
                            } label: {
                                Image(systemName: "chevron.right")
                                    .fontWeight(.semibold)
                            }
                            .disabled(Calendar.current.isDateInToday(selectedDate))
                        }
                        .padding(.horizontal)

                        let dayExpenses = store.expenses(for: selectedDate)
                        if dayExpenses.isEmpty {
                            Text(Calendar.current.isDateInToday(selectedDate) ? "No expenses yet today." : "No expenses on this day.")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, alignment: .center)
                                .padding(.vertical, 24)
                        } else {
                            LazyVStack(spacing: 0) {
                                ForEach(dayExpenses) { expense in
                                    ExpenseRowView(expense: expense, formatted: store.formatted)
                                        .padding(.horizontal)
                                        .padding(.vertical, 8)
                                        .contentShape(Rectangle())
                                        .onTapGesture { expenseToEdit = expense }
                                    if expense.id != dayExpenses.last?.id {
                                        Divider().padding(.leading)
                                    }
                                }
                            }
                            .background(.quaternary, in: RoundedRectangle(cornerRadius: 14))
                            .padding(.horizontal)
                        }
                    }
                }
                .padding(.bottom, 24)
            }
            .toolbar {
                ToolbarItem(placement: .principal) {
                    VStack(spacing: 1) {
                        Text("PennyPinch")
                            .font(.headline)
                        Text(store.currentDay, format: .dateTime.weekday(.wide).month(.wide).day())
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        showSettings = true
                    } label: {
                        Image(systemName: "gearshape")
                    }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showAddExpense = true
                    } label: {
                        Image(systemName: "plus")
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
            }
            .sheet(item: $expenseToEdit) { expense in
                AddExpenseView(expenseToEdit: expense)
                    .presentationDetents([.medium])
            }
            .sheet(isPresented: $showSettings) {
                SetupView(onCancel: { showSettings = false })
            }
        }
    }

    @ViewBuilder
    private func summaryCell(title: String, value: String, valueColor: Color = .primary) -> some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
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
}
