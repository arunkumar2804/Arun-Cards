import SwiftUI

struct LiquidGlassTabBar: View {
    @Binding var selectedTab: AppTab
    
    // This namespace is the secret to the "liquid" morphing effect
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                Button {
                    // Physics-based spring for the liquid snap
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7, blendDuration: 0.5)) {
                        selectedTab = tab
                        Haptics.play(style: .light)
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: tab.icon)
                            .font(.system(size: 20, weight: selectedTab == tab ? .bold : .medium))
                            .scaleEffect(selectedTab == tab ? 1.15 : 1.0)
                            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: selectedTab)
                        
                        if selectedTab == tab {
                            Text(tab.rawValue)
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .transition(.scale.combined(with: .opacity))
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .foregroundStyle(selectedTab == tab ? Color.white : Color.secondary)
                    // The Morphing Background Pill
                    .background {
                        if selectedTab == tab {
                            Capsule()
                                .fill(Color.primary.opacity(0.8))
                                // Connects the pill from the old tab to the new tab seamlessly
                                .matchedGeometryEffect(id: "ACTIVE_TAB", in: animation)
                                .shadow(color: .black.opacity(0.2), radius: 5, y: 3)
                        }
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        // 1. The Base Glass Effect
        .background(.ultraThinMaterial)
        .clipShape(Capsule())
        // 2. Inner Light Refraction (Top Edge)
        .overlay(
            Capsule()
                .stroke(LinearGradient(
                    colors: [.white.opacity(0.5), .clear, .white.opacity(0.1)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ), lineWidth: 1)
        )
        // 3. Ambient Shadow for Float Effect
        .shadow(color: .black.opacity(0.2), radius: 25, y: 15)
        .padding(.horizontal, 30)
        .padding(.bottom, 20)
    }
}
