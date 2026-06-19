import SwiftUI

private let supportedCurrencies = ["USD", "EUR", "GBP", "JPY", "CHF", "CAD", "AUD"]

struct SetupView: View {
    var onCancel: (() -> Void)? = nil

    @Environment(BudgetStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var amountText: String = ""
    @State private var currencyCode: String = "USD"
    @State private var showError = false

    var body: some View {
        NavigationStack {
            VStack(spacing: 32) {
                Spacer()

                VStack(spacing: 8) {
                    Image(systemName: "centsign.circle.fill")
                        .font(.system(size: 64))
                        .foregroundStyle(Sol.cyan)
                    Text("PennyPinch")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(Sol.base1)
                    Text("Set your monthly budget to get started.")
                        .font(.subheadline)
                        .foregroundStyle(Sol.base01)
                        .multilineTextAlignment(.center)
                }

                VStack(spacing: 16) {
                    // Amount input
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Monthly Budget")
                            .font(.caption)
                            .foregroundStyle(Sol.base01)
                            .textCase(.uppercase)
                        HStack {
                            Text(currencySymbol(for: currencyCode))
                                .font(.title2)
                                .foregroundStyle(Sol.base01)
                            TextField("0.00", text: $amountText)
                                .font(.title2)
                                .foregroundStyle(Sol.base1)
                                .tint(Sol.cyan)
                                .keyboardType(.decimalPad)
                                .onChange(of: amountText) { showError = false }
                        }
                        .padding()
                        .background(Sol.base02, in: RoundedRectangle(cornerRadius: 12))
                    }

                    // Currency picker
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Currency")
                            .font(.caption)
                            .foregroundStyle(Sol.base01)
                            .textCase(.uppercase)
                        Picker("Currency", selection: $currencyCode) {
                            ForEach(supportedCurrencies, id: \.self) { code in
                                Text("\(code) \(currencySymbol(for: code))").tag(code)
                            }
                        }
                        .pickerStyle(.menu)
                        .tint(Sol.cyan)
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Sol.base02, in: RoundedRectangle(cornerRadius: 12))
                    }

                    if showError {
                        Text("Please enter a valid amount greater than zero.")
                            .font(.caption)
                            .foregroundStyle(Sol.red)
                    }
                }
                .padding(.horizontal)

                Button(action: save) {
                    Text("Start Tracking")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Sol.cyan)
                        .foregroundStyle(Sol.base03)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                }
                .padding(.horizontal)

                Spacer()
            }
            .background(Sol.base03)
            .toolbarBackground(Sol.base03, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                if onCancel != nil {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") { onCancel?() }
                            .foregroundStyle(Sol.base01)
                    }
                }
            }
            .onAppear {
                if let budget = store.budget {
                    amountText = String(format: "%g", budget.monthlyAmount)
                    currencyCode = budget.currencyCode
                }
            }
        }
    }

    private func save() {
        guard let amount = Double(amountText.replacingOccurrences(of: ",", with: ".")),
              amount > 0 else {
            showError = true
            return
        }
        store.saveBudget(monthlyAmount: amount, currencyCode: currencyCode)
        onCancel?()
    }

    private func currencySymbol(for code: String) -> String {
        let locale = Locale(identifier: Locale.identifier(fromComponents: [NSLocale.Key.currencyCode.rawValue: code]))
        return locale.currencySymbol ?? code
    }
}

#Preview {
    let store = BudgetStore()
    SetupView()
        .environment(store)
        .preferredColorScheme(.dark)
}
