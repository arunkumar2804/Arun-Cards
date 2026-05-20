import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: AppTab = .home
    @State private var isShowingAddCard = false
    
    var body: some View {
        Group {
            // iOS 26 Native Liquid Glass Tab Bar
            if #available(iOS 26.0, *) {
                TabView(selection: $selectedTab) {
                    
                    // Home Tab
                    Tab(AppTab.home.rawValue, systemImage: AppTab.home.icon, value: .home) {
                        HomeView()
                    }
                    
                    // Dashboard Tab
                    Tab("Dashboard", systemImage: "rectangle.grid.2x2.fill", value: AppTab.home) {
                        NavigationStack { DashboardView() }
                    }
                    
                    // Expenses Tab
                    Tab(AppTab.expenses.rawValue, systemImage: AppTab.expenses.icon, value: .expenses) {
                        NavigationStack { ExpensesView() }
                    }
                    
                    // The detached Floating Action Button (FAB) via Search Role trick
                    Tab("Add", systemImage: "plus", value: .add, role: .search) {
                        Color.clear
                            .onAppear {
                                isShowingAddCard = true
                                // Instantly snap selection back to home view so the
                                // empty tab background does not display behind the sheet
                                selectedTab = .home
                            }
                    }
                    
                    // Settings Tab
                    Tab(AppTab.settings.rawValue, systemImage: AppTab.settings.icon, value: .settings) {
                        SettingsView()
                    }
                }
                .tabBarMinimizeBehavior(.onScrollDown)
                .toolbarBackground(.ultraThinMaterial, for: .tabBar)
                .toolbarBackground(.visible, for: .tabBar)
                .toolbarColorScheme(.dark, for: .tabBar)
                .sheet(isPresented: $isShowingAddCard) {
                    AddCardView()
                        .presentationDetents([.large])
                        .presentationCornerRadius(30)
                }
                
            } else {
                // Fallback implementation for older iOS targets
                ZStack(alignment: .bottom) {
                    TabView(selection: $selectedTab) {
                        HomeView()
                            .tabItem { Label(AppTab.home.rawValue, systemImage: AppTab.home.icon) }
                            .tag(AppTab.home)
                        
                        NavigationStack { DashboardView() }
                            .tabItem { Label("Dashboard", systemImage: "rectangle.grid.2x2.fill") }
                        
                        NavigationStack { ExpensesView() }
                            .tabItem { Label(AppTab.expenses.rawValue, systemImage: AppTab.expenses.icon) }
                            .tag(AppTab.expenses)
                        
                        // Fallback UI space holder for the Add Button
                        Color.clear
                            .tabItem { Label("Add", systemImage: "plus") }
                            .tag(AppTab.add)
                        
                        SettingsView()
                            .tabItem { Label(AppTab.settings.rawValue, systemImage: AppTab.settings.icon) }
                            .tag(AppTab.settings)
                    }
                    .onChange(of: selectedTab) { _, newValue in
                        if newValue == .add {
                            isShowingAddCard = true
                            selectedTab = .home
                        }
                    }
                }
                .sheet(isPresented: $isShowingAddCard) {
                    AddCardView()
                }
            }
        }
    }
}
