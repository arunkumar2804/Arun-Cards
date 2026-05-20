import SwiftUI
import SwiftData

struct ExpensesView: View {
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Expense.date, order: .reverse) private var expenses: [Expense]
    @State private var isPresentingAdd = false
    
    // Simple filters: by card and by date range
    @Query(sort: \Card.createdAt, order: .reverse) private var cards: [Card]
    @State private var selectedCard: Card? = nil
    @State private var dateRange: ClosedRange<Date>?
    
    var filteredExpenses: [Expense] {
        expenses.filter { exp in
            let cardMatch = selectedCard == nil || exp.card == selectedCard
            let dateMatch: Bool
            if let range = dateRange {
                dateMatch = range.contains(exp.date)
            } else { dateMatch = true }
            return cardMatch && dateMatch
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            List {
                if cards.count > 0 {
                    Section("Filters") {
                        Picker("Card", selection: $selectedCard) {
                            Text("All Cards").tag(Optional<Card>.none)
                            ForEach(cards) { card in
                                Text("\(card.issuer) •••• \(card.last4)").tag(Optional(card))
                            }
                        }
                        
                        // Simple quick range options
                        HStack {
                            Button("All Time") { dateRange = nil }
                            Spacer()
                            Button("Last 7d") {
                                let now = Date()
                                dateRange = Calendar.current.date(byAdding: .day, value: -7, to: now)! ... now
                            }
                            Button("30d") {
                                let now = Date()
                                dateRange = Calendar.current.date(byAdding: .day, value: -30, to: now)! ... now
                            }
                        }
                    }
                }
                
                Section("Recent Transactions") {
                    if filteredExpenses.isEmpty {
                        Text("No expenses yet").foregroundStyle(.secondary)
                    } else {
                        ForEach(filteredExpenses) { exp in
                            HStack {
                                VStack(alignment: .leading) {
                                    Text(exp.note.isEmpty ? "Expense" : exp.note)
                                        .font(.headline)
                                    Text(exp.date.formatted(date: .abbreviated, time: .shortened))
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Text("₹\(exp.amount, format: .number.precision(.fractionLength(2)))")
                                    .font(.headline)
                            }
                        }
                    }
                }
            }
            
            Button {
                isPresentingAdd = true
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "plus")
                        .font(.headline.weight(.bold))
                    Text("Add Expense")
                        .font(.headline)
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.accentColor)
                .clipShape(Capsule())
                .shadow(radius: 8, y: 4)
            }
            .padding()
            .sheet(isPresented: $isPresentingAdd) {
                AddExpenseView()
                    .presentationDetents([.medium, .large])
                    .presentationCornerRadius(24)
            }
        }
        .navigationTitle("Expenses")
    }
}

#Preview {
    NavigationStack { ExpensesView() }
        .modelContainer(for: [Card.self, Expense.self], inMemory: true)
}
