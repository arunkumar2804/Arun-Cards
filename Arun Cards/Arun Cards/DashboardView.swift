import SwiftUI
import SwiftData

struct DashboardView: View {
    @State private var isPresentingAdd = false
    
    var body: some View {
        NavigationStack {
            BankAccountsView()
                .navigationTitle("Dashboard")
                .toolbar { }
                .sheet(isPresented: $isPresentingAdd) {
                    AddAccountView()
                        .presentationDetents([.medium, .large])
                        .presentationCornerRadius(24)
                }
                .overlay(alignment: .bottomTrailing) {
                    Button { isPresentingAdd = true } label: {
                        HStack(spacing: 10) {
                            Image(systemName: "plus").font(.headline.weight(.bold))
                            Text("Add Account").font(.headline)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.accentColor)
                        .clipShape(Capsule())
                        .shadow(radius: 8, y: 4)
                    }
                    .padding()
                }
        }
    }
}

struct BankAccountsView: View {
    @Query(sort: \BankAccount.createdAt, order: .reverse) private var accounts: [BankAccount]
    @State private var selectedTab: Int = 0 // 0 = My, 1 = Others
    
    var myAccounts: [BankAccount] { accounts.filter { $0.isMine } }
    var otherAccounts: [BankAccount] { accounts.filter { !$0.isMine } }
    
    var body: some View {
        VStack(spacing: 16) {
            Picker("Accounts", selection: $selectedTab) {
                Text("My Accounts").tag(0)
                Text("Others").tag(1)
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            
            ScrollView {
                LazyVStack(spacing: 12) {
                    let source = selectedTab == 0 ? myAccounts : otherAccounts
                    if source.isEmpty {
                        Text("No accounts yet")
                            .foregroundStyle(.secondary)
                            .padding(.top: 40)
                    } else {
                        ForEach(source) { account in
                            ExpandableAccountCard(account: account)
                                .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
        }
    }
}

struct ExpandableAccountCard: View {
    let account: BankAccount
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Collapsed header
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(account.bankName)
                        .font(.headline)
                    Text("•••• \(account.accountNumber.suffix(4)) · \(account.fullName)")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            .contentShape(Rectangle())
            .onTapGesture {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.9)) {
                    isExpanded.toggle()
                }
            }
            
            if isExpanded {
                Divider()
                DetailRow(title: "Bank Name", value: account.bankName)
                DetailRow(title: "Full Name", value: account.fullName)
                DetailRow(title: "Account Number", value: account.accountNumber)
                DetailRow(title: "IFSC Code", value: account.ifscCode)
                DetailRow(title: "Branch", value: account.branch)
                DetailRow(title: "Account Type", value: account.accountType)
                DetailRow(title: "My Account", value: account.isMine ? "Yes" : "No")
            }
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

private struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer(minLength: 12)
            Text(value)
                .font(.subheadline)
            Button {
                UIPasteboard.general.string = value
                Haptics.notify(type: .success)
            } label: {
                Image(systemName: "doc.on.doc.fill")
                    .font(.caption)
            }
            .buttonStyle(.plain)
        }
    }
}

#Preview {
    DashboardView()
        .modelContainer(for: [BankAccount.self], inMemory: true)
}
