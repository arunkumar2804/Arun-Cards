import Foundation
import SwiftData

@Model
final class BankAccount {
    var id: UUID
    var bankName: String
    var fullName: String
    var accountNumber: String
    var ifscCode: String
    var branch: String
    var accountType: String
    var isMine: Bool
    var createdAt: Date
    
    init(id: UUID = UUID(), bankName: String, fullName: String, accountNumber: String, ifscCode: String, branch: String, accountType: String, isMine: Bool) {
        self.id = id
        self.bankName = bankName
        self.fullName = fullName
        self.accountNumber = accountNumber
        self.ifscCode = ifscCode
        self.branch = branch
        self.accountType = accountType
        self.isMine = isMine
        self.createdAt = Date()
    }
}
