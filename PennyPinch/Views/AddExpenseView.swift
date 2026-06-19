import SwiftUI

struct AddExpenseView: View {
    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var targetDate: Date = .now
    var expenseToEdit: Expense? = nil

    @State private var amountText = ""
    @State private var note = ""
    @State private var showError = false
    @FocusState private var amountFocused: Bool

    private var isEditing: Bool { expenseToEdit != nil }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                // Date banner (only shown when adding to a past day)
                if !isEditing && !Calendar.current.isDateInToday(targetDate) {
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                        Text("Adding to: \(targetDate.formatted(.dateTime.weekday(.wide).month(.wide).day()))")
                    }
                    .font(.subheadline)
                    .foregroundStyle(Sol.base01)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 4)
                }

                // Amount field
                VStack(alignment: .leading, spacing: 6) {
                    Text("Amount")
                        .font(.caption)
                        .foregroundStyle(Sol.base01)
                        .textCase(.uppercase)
                    HStack {
                        Text(currencySymbol)
                            .font(.title2)
                            .foregroundStyle(Sol.base01)
                        TextField("0.00", text: $amountText)
                            .font(.title2)
                            .foregroundStyle(Sol.base1)
                            .tint(Sol.cyan)
                            .keyboardType(.decimalPad)
                            .focused($amountFocused)
                            .onChange(of: amountText) { showError = false }
                    }
                    .padding()
                    .background(Sol.base02, in: RoundedRectangle(cornerRadius: 12))

                    if showError {
                        Text("Please enter a valid amount greater than zero.")
                            .font(.caption)
                            .foregroundStyle(Sol.red)
                    }
                }

                // Note field
                VStack(alignment: .leading, spacing: 6) {
                    Text("Description (optional)")
                        .font(.caption)
                        .foregroundStyle(Sol.base01)
                        .textCase(.uppercase)
                    TextField("What was it for?", text: $note)
                        .foregroundStyle(Sol.base1)
                        .tint(Sol.cyan)
                        .padding()
                        .background(Sol.base02, in: RoundedRectangle(cornerRadius: 12))
                }

                Spacer()

                if isEditing {
                    Button(role: .destructive) {
                        if let expense = expenseToEdit {
                            store.deleteExpense(expense)
                            dismiss()
                        }
                    } label: {
                        Text("Delete Expense")
                            .foregroundStyle(Sol.red)
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)
                    .tint(Sol.red)
                }
            }
            .padding()
            .background(Sol.base03)
            .navigationTitle(isEditing ? "Edit Expense" : "Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Sol.base03, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                        .foregroundStyle(Sol.base01)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(isEditing ? "Save" : "Add") { submit() }
                        .foregroundStyle(Sol.cyan)
                        .fontWeight(.semibold)
                }
            }
            .onAppear {
                amountFocused = true
                if let expense = expenseToEdit {
                    amountText = String(format: "%g", expense.amount)
                    note = expense.note
                }
            }
        }
    }

    private var currencySymbol: String {
        guard let code = store.budget?.currencyCode else { return "$" }
        let locale = Locale(identifier: Locale.identifier(fromComponents: [NSLocale.Key.currencyCode.rawValue: code]))
        return locale.currencySymbol ?? code
    }

    private func submit() {
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else {
            showError = true
            return
        }
        let trimmedNote = note.trimmingCharacters(in: .whitespaces)
        if let existing = expenseToEdit {
            store.updateExpense(existing, amount: amount, note: trimmedNote)
        } else {
            let date: Date
            if Calendar.current.isDateInToday(targetDate) {
                date = Date()
            } else {
                date = Calendar.current.date(bySettingHour: 12, minute: 0, second: 0, of: targetDate) ?? targetDate
            }
            store.addExpense(amount: amount, note: trimmedNote, date: date)
        }
        dismiss()
    }
}

#Preview {
    let store = BudgetStore()
    AddExpenseView()
        .environment(store)
        .preferredColorScheme(.dark)
}
