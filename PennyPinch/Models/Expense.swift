import Foundation

struct Expense: Codable, Identifiable {
    let id: UUID
    var amount: Double
    var note: String
    var date: Date
}
