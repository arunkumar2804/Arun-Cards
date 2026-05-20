import Foundation
import LocalAuthentication
import SwiftUI

@Observable
class AuthManager {
    var isAuthenticated = false
    var isAppLocked = true
    var isAuthenticating = false
    
    // Hardcoded PIN per your request
    let defaultPin = "4575"
    var enteredPin = ""
    
    // We use UserDefaults to remember this setting across app launches
    var faceIDEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "faceIDEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "faceIDEnabled") }
    }
    
    var autoLockTimeout: TimeInterval = 0
    private var lastBackgroundTime: Date?

    init() {
        // Default FaceID to true on first launch
        if UserDefaults.standard.object(forKey: "faceIDEnabled") == nil {
            self.faceIDEnabled = true
        }
    }

    func authenticate() {
        guard faceIDEnabled, !isAuthenticating else { return }
        
        isAuthenticating = true
        let context = LAContext()
        var error: NSError?
        
        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: "Unlock Arun Cards") { success, _ in
                DispatchQueue.main.async {
                    self.isAuthenticating = false
                    if success {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                            self.unlockApp()
                        }
                    } else {
                        Haptics.notify(type: .error)
                    }
                }
            }
        } else {
            DispatchQueue.main.async {
                self.isAuthenticating = false
                // If no Face ID on device, fallback to PIN is handled by the UI
            }
        }
    }
    
    // PIN Pad Logic
    func enterPinDigit(_ digit: String) {
        guard enteredPin.count < 4 else { return }
        enteredPin.append(digit)
        Haptics.play(style: .light)
        
        if enteredPin.count == 4 {
            verifyPin()
        }
    }
    
    func deletePinDigit() {
        guard !enteredPin.isEmpty else { return }
        enteredPin.removeLast()
        Haptics.play(style: .soft)
    }
    
    private func verifyPin() {
        if enteredPin == defaultPin {
            Haptics.notify(type: .success)
            unlockApp()
        } else {
            Haptics.notify(type: .error)
            // Shake animation can be added here, reset pin for now
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                self.enteredPin = ""
            }
        }
    }
    
    private func unlockApp() {
        enteredPin = "" // reset
        withAnimation(.spring(response: 0.6, dampingFraction: 0.8)) {
            isAuthenticated = true
            isAppLocked = false
        }
    }
    
    func lockApp() {
        withAnimation(.spring(response: 0.4, dampingFraction: 1.0)) {
            isAuthenticated = false
            isAppLocked = true
        }
    }
    
    // ... keep your handleBackgrounding() and handleForegrounding() exactly the same ...
    func handleBackgrounding() {
        lastBackgroundTime = Date()
        if autoLockTimeout == 0 { lockApp() }
    }
    
    func handleForegrounding() {
        guard let lastTime = lastBackgroundTime else { return }
        if Date().timeIntervalSince(lastTime) >= autoLockTimeout { lockApp() }
    }
}
