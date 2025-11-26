/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
Modern SwiftUI sheet for creating new documents.
*/

import SwiftUI

struct AddDocumentView: View {
    @EnvironmentObject var dataManager: DataManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var documentContent: String = ""
    @FocusState private var focusedField: Field?
    
    init() {
        // Set TextEditor background to transparent
        UITextView.appearance().backgroundColor = .clear
        UITextView.appearance().textColor = .white
    }
    
    enum Field {
        case title, content
    }
    
    var isValidInput: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !documentContent.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                LinearGradient(
                    colors: [Color.appDarkNavy, Color.appDarkTeal, Color.appMidTeal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header icon
                        Image(systemName: "doc.badge.plus")
                            .font(.system(size: 60))
                            .foregroundStyle(
                                LinearGradient(
                                    colors: [Color.appLimeGreen, Color.appNeonGreen],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .appNeonGreen.opacity(0.5), radius: 20)
                            .padding(.top, 20)
                        
                        // Title input
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Title", systemImage: "textformat")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                            
                            ZStack(alignment: .leading) {
                                // Placeholder text
                                if title.isEmpty {
                                    Text("Enter document title")
                                        .foregroundColor(.appTextTertiary)
                                        .font(.body)
                                        .padding(.leading, 16)
                                }
                                
                                TextField("", text: $title)
                                    .focused($focusedField, equals: .title)
                                    .textFieldStyle(.plain)
                                    .font(.body)
                                    .foregroundColor(.appTextPrimary)
                                    .padding(16)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.appCardDark)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.appNeonGreen.opacity(0.3), lineWidth: 1.5)
                                    )
                                    .shadow(color: Color.black.opacity(0.4), radius: 6, x: 0, y: 3)
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        // Body input
                        VStack(alignment: .leading, spacing: 8) {
                            Label("Content", systemImage: "text.alignleft")
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.appTextPrimary)
                            
                            ZStack(alignment: .topLeading) {
                                if documentContent.isEmpty {
                                    Text("Type or paste document content here...")
                                        .foregroundColor(.appTextTertiary)
                                        .font(.body)
                                        .padding(.horizontal, 20)
                                        .padding(.vertical, 16)
                                        .allowsHitTesting(false)
                                }
                                
                                TextEditorWithClearBackground(text: $documentContent)
                                    .frame(minHeight: 200)
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                            }
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.appCardDark)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.appNeonGreen.opacity(0.3), lineWidth: 1.5)
                                    )
                                    .shadow(color: Color.black.opacity(0.4), radius: 6, x: 0, y: 3)
                            )
                        }
                        .padding(.horizontal, 20)
                        
                        // Create button
                        Button(action: createDocument) {
                            HStack {
                                Image(systemName: "plus.circle.fill")
                                    .font(.body.weight(.semibold))
                                Text("Create Document")
                                    .font(.headline)
                            }
                            .foregroundColor(isValidInput ? .appDarkNavy : .appTextSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(
                                    colors: isValidInput ? [Color.appLimeGreen, Color.appNeonGreen] : [Color.gray, Color.gray.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(14)
                            .shadow(color: isValidInput ? .appNeonGreen.opacity(0.3) : .clear, radius: 8, x: 0, y: 4)
                        }
                        .disabled(!isValidInput)
                        .padding(.horizontal, 20)
                        .padding(.top, 8)
                    }
                    .padding(.bottom, 40)
                }
            }
            .navigationTitle("New Document")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.appTextSecondary)
                }
            }
            .onAppear {
                focusedField = .title
            }
        }
    }
    
    private func createDocument() {
        var newDocument = Document(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            body: documentContent.trimmingCharacters(in: .whitespacesAndNewlines)
        )
        newDocument.source = .manual
        
        dataManager.addDocument(newDocument)
        dismiss()
    }
}

// Custom TextEditor with clear background
struct TextEditorWithClearBackground: UIViewRepresentable {
    @Binding var text: String
    
    func makeUIView(context: Context) -> UITextView {
        let textView = UITextView()
        textView.backgroundColor = .clear
        textView.textColor = .white
        textView.font = UIFont.systemFont(ofSize: 17)
        textView.isScrollEnabled = true
        textView.isEditable = true
        textView.isUserInteractionEnabled = true
        textView.delegate = context.coordinator
        return textView
    }
    
    func updateUIView(_ uiView: UITextView, context: Context) {
        if uiView.text != text {
            uiView.text = text
        }
        uiView.backgroundColor = .clear
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextViewDelegate {
        var parent: TextEditorWithClearBackground
        
        init(_ parent: TextEditorWithClearBackground) {
            self.parent = parent
        }
        
        func textViewDidChange(_ textView: UITextView) {
            parent.text = textView.text
        }
    }
}

#Preview {
    AddDocumentView()
        .environmentObject(DataManager.shared)
}
