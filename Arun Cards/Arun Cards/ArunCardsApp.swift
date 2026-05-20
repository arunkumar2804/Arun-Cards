import SwiftUI
import SwiftData

@main
struct ArunCardsApp: App {
    @Environment(\.scenePhase) private var scenePhase
    @State private var authManager = AuthManager()
    @State private var homeViewModel = HomeViewModel()
    @AppStorage("appTheme") private var appTheme: AppTheme = .system
    
    // THE FIX: Explicitly create the database container
    let container: ModelContainer
    
    init() {
        do {
            container = try ModelContainer(for: Card.self, Expense.self, BankAccount.self)
        } catch {
            fatalError("Failed to initialize SwiftData container: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                MainTabView()
                    .environment(authManager)
                    .environment(homeViewModel)
                
                if authManager.isAppLocked || scenePhase != .active {
                    LockScreenView()
                        .environment(authManager)
                        .background(.ultraThinMaterial)
                        .ignoresSafeArea()
                        .transition(.opacity)
                        .zIndex(2)
                }
            }
            .preferredColorScheme(appTheme.colorScheme)
        }
        // Bind the guaranteed container to the app
        .modelContainer(container)
        .onChange(of: scenePhase) { oldPhase, newPhase in
            switch newPhase {
            case .background, .inactive:
                authManager.handleBackgrounding()
            case .active:
                authManager.handleForegrounding()
            @unknown default:
                break
            }
        }
    }
}
