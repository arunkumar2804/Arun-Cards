import SwiftUI
import SwiftData

struct AddAccountView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var bankName = ""
    @State private var fullName = ""
    @State private var accountNumber = ""
    @State private var ifscCode = ""
    @State private var branch = ""
    @State private var accountType = "Savings"
    @State private var isMine = true
    
    private let accountTypes = ["Savings", "Current", "Salary", "NRO", "NRE", "Other"]
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Bank Details") {
                    TextField("Bank Name", text: $bankName)
                    TextField("Branch", text: $branch)
                    Picker("Account Type", selection: $accountType) {
                        ForEach(accountTypes, id: \.self) { Text($0) }
                    }
                }
                
                Section("Account Holder") {
                    TextField("Full Name", text: $fullName)
                    TextField("Account Number", text: $accountNumber)
                        .keyboardType(.numberPad)
                    TextField("IFSC Code", text: $ifscCode)
                        .textInputAutocapitalization(.characters)
                }
                
                Section {
                    Toggle("My account", isOn: $isMine)
                }
            }
            .navigationTitle("Add Account")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) { Button("Save") { save() }.disabled(!isValid) }
            }
        }
    }
    
    private var isValid: Bool {
        !bankName.isEmpty && !fullName.isEmpty && !accountNumber.isEmpty && !ifscCode.isEmpty && !branch.isEmpty
    }
    
    private func save() {
        let account = BankAccount(bankName: bankName, fullName: fullName, accountNumber: accountNumber, ifscCode: ifscCode, branch: branch, accountType: accountType, isMine: isMine)
        modelContext.insert(account)
        do {
            try modelContext.save()
            Haptics.notify(type: .success)
            dismiss()
        } catch {
            Haptics.notify(type: .error)
            print("Failed to save account: \(error)")
        }
    }
}

#Preview {
    AddAccountView()
        .modelContainer(for: [BankAccount.self], inMemory: true)
}
