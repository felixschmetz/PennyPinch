import SwiftUI

struct ExpenseRowView: View {
    let expense: Expense
    let formatted: (Double) -> String

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                if expense.note.isEmpty {
                    Text("No description")
                        .italic()
                        .foregroundStyle(Sol.base01)
                } else {
                    Text(expense.note)
                        .foregroundStyle(Sol.base1)
                }
                Text(expense.date, format: .dateTime.hour().minute())
                    .font(.caption)
                    .foregroundStyle(Sol.base01)
            }
            Spacer()
            Text(formatted(expense.amount))
                .font(.headline)
                .foregroundStyle(Sol.base1)
        }
        .padding(.vertical, 2)
    }
}
