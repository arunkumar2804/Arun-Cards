import SwiftUI

@Observable
class HomeViewModel {
    var selectedCard: Card?
    var isNumberRevealed = false
    private var hideTask: Task<Void, Never>?
    
    func toggleCardSelection(for card: Card) {
        if selectedCard == card {
            selectedCard = nil
            lockCardDetails()
        } else {
            selectedCard = card
            lockCardDetails()
        }
    }
    
    // Face ID removed: Instantly reveals the number and starts the auto-hide timer
    func revealCardDetails() {
        withAnimation(.easeInOut) {
            isNumberRevealed = true
        }
        Haptics.notify(type: .success)
        startAutoHideTimer()
    }
    
    func lockCardDetails() {
        hideTask?.cancel()
        withAnimation(.easeInOut) {
            isNumberRevealed = false
        }
    }
    
    private func startAutoHideTimer() {
        hideTask?.cancel()
        hideTask = Task {
            try? await Task.sleep(for: .seconds(10))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self.lockCardDetails()
            }
        }
    }
}
