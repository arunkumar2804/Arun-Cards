import SwiftUI
import WebKit

// MARK: - Native SVG Renderer
struct NativeSVGView: UIViewRepresentable {
    let svgData: Data
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.isUserInteractionEnabled = false
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        let svgString = String(data: svgData, encoding: .utf8) ?? ""
        let html = """
        <html>
        <head>
        <style>
            body, html { margin: 0; padding: 0; width: 100%; height: 100%; overflow: hidden; background: transparent; }
            svg { width: 100vw; height: 100vh; object-fit: cover; }
        </style>
        </head>
        <body>\(svgString)</body>
        </html>
        """
        uiView.loadHTMLString(html, baseURL: nil)
    }
}

// MARK: - Main Card View
struct CardView: View {
    let card: Card
    let isRevealed: Bool
    
    var body: some View {
        // Outer VStack with 0 spacing so we can tightly control the layout with Spacers
        VStack(alignment: .leading, spacing: 0) {
            
            // Top Row: Only the Wifi Icon aligned to the right
            HStack {
                Spacer()
                Image(systemName: "contactless.radiowaves.right")
                    .font(.title2)
            }
            
            // Pushes the details down to the center
            Spacer()
            
            // Center Content: Number, Name, CVV, Expiry
            VStack(alignment: .leading, spacing: 20) {
                // Card Number & Copy Button
                HStack(spacing: 12) {
                    Text(isRevealed ? card.fullNumber : "**** **** **** \(card.last4)")
                        .font(.system(size: 22, weight: .medium, design: .monospaced))
                        .tracking(2)
                        .contentTransition(.numericText())
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    
                    if isRevealed {
                        Button {
                            UIPasteboard.general.string = card.fullNumber
                            Haptics.notify(type: .success)
                        } label: {
                            Image(systemName: "doc.on.doc.fill")
                                .font(.system(size: 16))
                                .foregroundStyle(.primary)
                                .padding(8)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                        .transition(.scale.combined(with: .opacity))
                    }
                }
                
                // Cardholder, CVV, and Valid Thru Row
                HStack {
                    VStack(alignment: .leading) {
                        Text("CARDHOLDER")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(card.cardholderName)
                            .font(.subheadline.bold())
                    }
                    
                    Spacer()
                    
                    if isRevealed && !card.cvv.isEmpty {
                        VStack(alignment: .trailing) {
                            Text("CVV")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                            Text(card.cvv)
                                .font(.subheadline.bold())
                        }
                        .padding(.trailing, 10)
                    }
                    
                    VStack(alignment: .trailing) {
                        Text("VALID THRU")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        Text(card.expiry)
                            .font(.subheadline.bold())
                    }
                }
            }
            
            // This 40pt spacer + the 20pt bottom padding guarantees exactly 60pts
            // of empty space at the bottom (25% of the 240pt card height) for your network logo.
            Spacer().frame(height: 40)
        }
        .foregroundStyle(card.customImageData != nil ? .white : (card.colors.first == .white ? .black : .white))
        .padding(.top, 25)
        .padding(.horizontal, 25)
        .padding(.bottom, 20)
        .frame(height: 240) // Fixed Card Height
        .frame(maxWidth: .infinity)
        .background {
            if let imageData = card.customImageData {
                if card.isSvgImage {
                    NativeSVGView(svgData: imageData)
                        .overlay(Color.black.opacity(0.3))
                } else if let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .overlay(Color.black.opacity(0.3))
                }
            } else {
                LinearGradient(colors: card.colors, startPoint: .topLeading, endPoint: .bottomTrailing)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(LinearGradient(colors: [.white.opacity(0.6), .clear, .white.opacity(0.2)], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1)
        )
        .shadow(color: card.colors.last?.opacity(0.4) ?? .black.opacity(0.3), radius: 15, y: 10)
    }
}
