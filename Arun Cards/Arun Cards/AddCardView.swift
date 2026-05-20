import SwiftUI
import PhotosUI
import SwiftData
import UniformTypeIdentifiers

struct AddCardView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var issuer = ""
    @State private var cardholderName = "Arun Kumar"
    @State private var fullNumber = ""
    @State private var expiry = ""
    @State private var cvv = ""
    @State private var selectedColor: Color = .blue
    
    @State private var photoItem: PhotosPickerItem?
    @State private var customImageData: Data?
    @State private var isSvgImage = false
    @State private var isShowingFileImporter = false
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Card Details") {
                    TextField("Bank / Issuer (e.g. Chase)", text: $issuer)
                    TextField("Cardholder Name", text: $cardholderName)
                    
                    TextField("Card Number", text: $fullNumber)
                        .keyboardType(.numberPad)
                        .onChange(of: fullNumber) { oldValue, newValue in
                            let filtered = newValue.filter { $0.isNumber }
                            if filtered.count > 16 {
                                fullNumber = String(filtered.prefix(16))
                            } else if filtered != newValue {
                                fullNumber = filtered
                            }
                        }
                    
                    HStack {
                        TextField("Expiry (MM/YY)", text: $expiry)
                            .keyboardType(.numberPad)
                            .onChange(of: expiry) { oldValue, newValue in
                                let isBackspace = newValue.count < oldValue.count
                                var digits = newValue.filter { $0.isNumber }
                                
                                if isBackspace && oldValue.hasSuffix("/") {
                                    digits = String(digits.dropLast())
                                }
                                
                                if digits.count == 1, let firstDigit = Int(digits), firstDigit > 1 {
                                    digits = "0\(firstDigit)"
                                }
                                
                                if digits.count >= 2 {
                                    let monthStr = String(digits.prefix(2))
                                    if let monthInt = Int(monthStr), monthInt > 12 {
                                        digits = "12" + digits.dropFirst(2)
                                    } else if let monthInt = Int(monthStr), monthInt == 0 {
                                        digits = "01" + digits.dropFirst(2)
                                    }
                                }
                                
                                if digits.count > 4 {
                                    digits = String(digits.prefix(4))
                                }
                                
                                if digits.count >= 2 {
                                    let month = digits.prefix(2)
                                    let year = String(digits.dropFirst(2))
                                    expiry = year.isEmpty ? "\(month)/" : "\(month)/\(year)"
                                } else {
                                    expiry = digits
                                }
                            }
                        
                        TextField("CVV", text: $cvv)
                            .keyboardType(.numberPad)
                            .onChange(of: cvv) { oldValue, newValue in
                                let filtered = newValue.filter { $0.isNumber }
                                if filtered.count > 4 {
                                    cvv = String(filtered.prefix(4))
                                } else if filtered != newValue {
                                    cvv = filtered
                                }
                            }
                    }
                }
                
                Section("Card Design") {
                    ColorPicker("Primary Color", selection: $selectedColor)
                    
                    PhotosPicker(selection: $photoItem, matching: .images, photoLibrary: .shared()) {
                        Label("Choose from Photos", systemImage: "photo")
                    }
                    
                    Button {
                        isShowingFileImporter = true
                    } label: {
                        Label("Import from Files / SVG", systemImage: "folder")
                    }
                    .foregroundStyle(.primary)
                    
                    if customImageData != nil {
                        Text("Custom Design Applied!")
                            .font(.caption)
                            .foregroundStyle(.green)
                            .frame(maxWidth: .infinity, alignment: .center)
                            .padding(.top, 5)
                        
                        Button("Remove Image", role: .destructive) {
                            withAnimation {
                                self.customImageData = nil
                                self.photoItem = nil
                                self.isSvgImage = false
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .navigationTitle("New Card")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") { saveCard() }
                    .disabled(issuer.isEmpty || fullNumber.count < 15 || expiry.count < 5 || cvv.count < 3)
                }
            }
            .fileImporter(isPresented: $isShowingFileImporter, allowedContentTypes: [.image, .svg], allowsMultipleSelection: false) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    if url.startAccessingSecurityScopedResource() {
                        defer { url.stopAccessingSecurityScopedResource() }
                        if let data = try? Data(contentsOf: url) {
                            customImageData = data
                            isSvgImage = url.pathExtension.lowercased() == "svg"
                            Haptics.play(style: .medium)
                        }
                    }
                case .failure(let error):
                    print("Error importing file: \(error)")
                }
            }
        }
    }
    
    private func saveCard() {
        let last4 = String(fullNumber.suffix(4))
        let newCard = Card(
            issuer: issuer,
            cardholderName: cardholderName,
            last4: last4.isEmpty ? "0000" : last4,
            fullNumber: fullNumber,
            expiry: expiry,
            cvv: cvv,
            balance: 0.0,
            colors: [selectedColor, selectedColor.opacity(0.5)],
            customImageData: customImageData,
            isSvgImage: isSvgImage
        )
        
        // THE FIX: Strict error handling loop to guarantee data insertion
        do {
            modelContext.insert(newCard)
            try modelContext.save()
            Haptics.notify(type: .success)
            dismiss()
        } catch {
            print("CRITICAL ERROR SAVING TO DATABASE: \(error.localizedDescription)")
            Haptics.notify(type: .error)
        }
    }
}
