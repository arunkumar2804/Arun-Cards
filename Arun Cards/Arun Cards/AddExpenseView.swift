import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Environment(HomeViewModel.self) private var homeVM
    
    @Query(sort: \Card.createdAt, order: .reverse) private var cards: [Card]
    
    @State private var amountText: String = ""
    @State private var note: String = ""
    @State private var date: Date = Date()
    @State private var selectedCard: Card?
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Amount") {
                    HStack {
                        Text("₹")
                        TextField("0", text: $amountText)
                            .keyboardType(.decimalPad)
                    }
                }
                
                Section("Details") {
                    TextField("Description", text: $note)
                    DatePicker("Date & Time", selection: $date, displayedComponents: [.date, .hourAndMinute])
                }
                
                Section("Select Card") {
                    Picker("Card", selection: $selectedCard) {
                        Text("None").tag(Optional<Card>.none)
                        ForEach(cards) { card in
                            Text("\(card.issuer) •••• \(card.last4)").tag(Optional(card))
                        }
                    }
                }
            }
            .navigationTitle("Add Expense")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") { saveExpense() }
                        .disabled(!isValid)
                }
            }
            .onAppear {
                if selectedCard == nil {
                    selectedCard = homeVM.selectedCard ?? cards.first
                }
            }
        }
    }
    
    private var isValid: Bool {
        Double(amountText.filter { !$0.isWhitespace }) != nil && selectedCard != nil
    }
    
    private func saveExpense() {
        guard let amount = Double(amountText) else { return }
        let expense = Expense(amount: amount, note: note, date: date, createdAt: Date(), card: selectedCard)
        modelContext.insert(expense)
        do {
            try modelContext.save()
            Haptics.notify(type: .success)
            dismiss()
        } catch {
            print("Failed saving expense: \(error)")
            Haptics.notify(type: .error)
        }
    }
}

#Preview {
    AddExpenseView()
        .modelContainer(for: [Card.self, Expense.self], inMemory: true)
        .environment(HomeViewModel())
}
