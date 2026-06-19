import Foundation

struct Budget: Codable {
    var monthlyAmount: Double
    var currencyCode: String
    var startDate: Date
}
