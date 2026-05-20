import SwiftUI

struct LockScreenView: View {
    @Environment(AuthManager.self) private var authManager
    let columns = [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())]
    let keypad: [[String]] = [
        ["1", "2", "3"],
        ["4", "5", "6"],
        ["7", "8", "9"],
        ["faceid", "0", "delete.left"]
    ]
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 60, weight: .thin))
                .foregroundStyle(.primary)
                .symbolEffect(.bounce, options: .repeating)
            
            Text("Enter PIN")
                .font(.title2.bold())
            
            // PIN Indicators
            HStack(spacing: 20) {
                ForEach(0..<4, id: \.self) { index in
                    Circle()
                        .strokeBorder(Color.primary, lineWidth: 1.5)
                        .background(Circle().fill(index < authManager.enteredPin.count ? Color.primary : Color.clear))
                        .frame(width: 16, height: 16)
                        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: authManager.enteredPin.count)
                }
            }
            .padding(.bottom, 30)
            
            // Custom Keypad
            LazyVGrid(columns: columns, spacing: 15) {
                ForEach(keypad.flatMap { $0 }, id: \.self) { button in
                    Button(action: {
                        handleButtonPress(button)
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.primary.opacity(0.1))
                                .frame(width: 75, height: 75)
                            
                            if button == "faceid" {
                                Image(systemName: button)
                                    .font(.title)
                                    .opacity(authManager.faceIDEnabled ? 1.0 : 0.0) // Hide if disabled
                            } else if button == "delete.left" {
                                Image(systemName: button)
                                    .font(.title)
                            } else {
                                Text(button)
                                    .font(.system(size: 32, weight: .regular))
                            }
                        }
                        .foregroundStyle(.primary)
                    }
                    .disabled(button == "faceid" && !authManager.faceIDEnabled)
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(UIColor.systemGroupedBackground))
        .onAppear {
            if authManager.isAppLocked && authManager.faceIDEnabled {
                authManager.authenticate()
            }
        }
    }
    
    private func handleButtonPress(_ button: String) {
        if button == "delete.left" {
            authManager.deletePinDigit()
        } else if button == "faceid" {
            authManager.authenticate()
        } else {
            authManager.enterPinDigit(button)
        }
    }
}
