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
                        .foregroundStyle(.secondary)
                } else {
                    Text(expense.note)
                        .foregroundStyle(.primary)
                }
                Text(expense.date, format: .dateTime.hour().minute())
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            Spacer()
            Text(formatted(expense.amount))
                .font(.headline)
                .foregroundStyle(.primary)
        }
        .padding(.vertical, 2)
    }
}
