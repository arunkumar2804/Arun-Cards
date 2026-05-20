import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(HomeViewModel.self) private var viewModel
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Card.createdAt, order: .reverse) private var cards: [Card]
    @Namespace private var cardNamespace
    @Query(sort: \Expense.date, order: .reverse) private var allExpenses: [Expense]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 30) {
                // Dynamic Header: Swaps Balance for Bank Name on selection
                HStack {
                    if let selectedCard = viewModel.selectedCard {
                        // Title shown above the selected card
                        Text(selectedCard.issuer)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .transition(.opacity.combined(with: .move(edge: .bottom)))
                        
                        Spacer()
                    } else {
                        // Default Total Expenses Header
                        VStack(alignment: .leading) {
                            Text("Total Expenses")
                                .foregroundStyle(.secondary)
                            let total = allExpenses.reduce(0.0) { $0 + $1.amount }
                            Text("₹\(total, format: .number.precision(.fractionLength(2)))")
                                .font(.system(size: 34, weight: .bold, design: .rounded))
                                .contentTransition(.numericText())
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                        
                        Spacer()
                        
                        Image(systemName: "person.crop.circle.fill")
                            .resizable()
                            .frame(width: 45, height: 45)
                            .foregroundStyle(.secondary.opacity(0.5))
                            .transition(.opacity)
                    }
                }
                .padding(.horizontal)
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: viewModel.selectedCard)
                
                // Card Stack
                ZStack(alignment: .top) {
                    if cards.isEmpty {
                        Text("No cards yet. Tap + to add one.")
                            .foregroundStyle(.secondary)
                            .padding(.top, 100)
                    }
                    
                    ForEach(Array(cards.enumerated()), id: \.element.id) { index, card in
                        let isSelected = viewModel.selectedCard == card
                        let isExpanded = viewModel.selectedCard != nil
                        
                        CardView(card: card, isRevealed: isSelected && viewModel.isNumberRevealed)
                            .matchedGeometryEffect(id: card.id, in: cardNamespace)
                            .offset(y: isExpanded ? (isSelected ? 0 : 500 + CGFloat(index * 30)) : CGFloat(index * 70))
                            .scaleEffect(isExpanded && !isSelected ? 0.9 : 1.0)
                            .blur(radius: isExpanded && !isSelected ? 10 : 0)
                            .opacity(isExpanded && !isSelected ? 0.4 : 1.0)
                            .zIndex(isSelected ? 100 : Double(cards.count - index))
                            .onTapGesture {
                                withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                                    viewModel.toggleCardSelection(for: card)
                                    Haptics.play(style: .rigid)
                                }
                            }
                    }
                }
                .padding(.horizontal)
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: cards)
                
                // Action Buttons and Recent Transactions
                if let selectedCard = viewModel.selectedCard {
                    VStack(spacing: 20) {
                        Button {
                            Haptics.play(style: .light)
                            if viewModel.isNumberRevealed {
                                viewModel.lockCardDetails()
                            } else {
                                viewModel.revealCardDetails()
                            }
                        } label: {
                            HStack {
                                Image(systemName: viewModel.isNumberRevealed ? "eye.slash.fill" : "eye.fill")
                                Text(viewModel.isNumberRevealed ? "Hide Number" : "Reveal Number")
                            }
                            .font(.headline)
                            .foregroundStyle(.primary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                        }
                        
                        Button(role: .destructive) {
                            withAnimation(.spring(response: 0.5, dampingFraction: 0.8)) {
                                modelContext.delete(selectedCard)
                                try? modelContext.save()
                                viewModel.selectedCard = nil
                                viewModel.isNumberRevealed = false
                            }
                            Haptics.notify(type: .warning)
                        } label: {
                            HStack {
                                Image(systemName: "trash.fill")
                                Text("Delete Card")
                            }
                            .font(.headline)
                            .foregroundStyle(.red)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(.ultraThinMaterial)
                            .clipShape(Capsule())
                        }
                        
                        // Recent Transactions Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recent Transactions")
                                .font(.title3.bold())
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(.top, 10)
                            
                            // Inline query for expenses filtered by selected card
                            TransactionsListView(card: selectedCard)
                        }
                        .padding(.top, 10)
                        
                        Spacer(minLength: 60)
                    }
                    .padding(.horizontal)
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            }
            .padding(.top)
        }
        .scrollIndicators(.hidden)
    }
}
struct TransactionsListView: View {
    let card: Card
    @Query(sort: \Expense.date, order: .reverse) private var allExpenses: [Expense]
    
    var body: some View {
        let expenses = allExpenses.filter { $0.card?.id == card.id }
        if expenses.isEmpty {
            Text("No transactions yet")
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(spacing: 10) {
                ForEach(expenses) { exp in
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(exp.note.isEmpty ? "Expense" : exp.note)
                                .font(.subheadline.weight(.semibold))
                            Text(exp.date.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("₹\(exp.amount, format: .number.precision(.fractionLength(2)))")
                            .font(.subheadline.weight(.semibold))
                    }
                    .padding(12)
                    .background(.ultraThinMaterial)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
            }
        }
    }
}

