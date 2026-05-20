import Foundation

enum AppTab: String, CaseIterable {
    case home = "Home"
    case expenses = "Expenses"
    case add = "Add" // <-- NEW CASE
    case settings = "Settings"
    
    var icon: String {
        switch self {
        case .home: return "creditcard.fill"
        case .expenses: return "chart.pie.fill"
        case .add: return "plus" // <-- NEW ICON
        case .settings: return "gearshape.fill"
        }
    }
}
