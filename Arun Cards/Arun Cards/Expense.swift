import Foundation
import SwiftData

@Model
final class Expense {
    @Attribute(.unique) var id: UUID
    var amount: Double
    var note: String
    var date: Date
    var createdAt: Date
    var card: Card?
    
    init(id: UUID = UUID(), amount: Double, note: String, date: Date = Date(), createdAt: Date = Date(), card: Card?) {
        self.id = id
        self.amount = amount
        self.note = note
        self.date = date
        self.createdAt = createdAt
        self.card = card
    }
}
