/*
See the LICENSE.txt file for this sample's licensing information.

Abstract:
Modern SwiftUI view that displays document details and allows asking questions with BERT.
*/

import SwiftUI

struct DocumentDetailView: View {
    @Binding var document: Document
    @StateObject private var dataManager = DataManager.shared
    @State private var question: String = ""
    @State private var isSearching: Bool = false
    @State private var highlightedRange: Range<String.Index>?
    @State private var answerText: String = ""
    @State private var isEditingDocument: Bool = false
    @State private var editedDocumentText: String = ""
    @State private var showFlashcardCreated: Bool = false
    @FocusState private var isQuestionFieldFocused: Bool
    @FocusState private var isDocumentFieldFocused: Bool
    @Environment(\.dismiss) private var dismiss
    
    let onDelete: () -> Void
    private let bert = BERT()
    
    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.appDarkNavy, Color.appDarkTeal, Color.appMidTeal],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Question input section
                questionSection
                
                // Document content
                documentContentSection
            }
        }
        .navigationTitle(document.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Menu {
                    Button(role: .destructive, action: {
                        onDelete()
                        dismiss()
                    }) {
                        Label("Delete Document", systemImage: "trash")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.body.weight(.medium))
                }
            }
        }
    }
    
    private var questionSection: some View {
        VStack(spacing: 16) {
            // Header
            HStack {
                Image(systemName: "questionmark.circle.fill")
                    .font(.title3)
                    .foregroundColor(.appNeonGreen)
                
                Text("Ask a Question")
                    .font(.headline)
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            
            // Question input
            HStack(spacing: 12) {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.appNeonGreen)
                    .font(.body)
                
                TextField("What would you like to know?", text: $question)
                    .focused($isQuestionFieldFocused)
                    .textFieldStyle(.plain)
                    .font(.body)
                    .foregroundColor(.appTextPrimary)
                    .submitLabel(.search)
                    .onSubmit {
                        searchForAnswer()
                    }
                    .disabled(isSearching)
                
                if !question.isEmpty {
                    Button(action: {
                        question = ""
                        answerText = ""
                        highlightedRange = nil
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.appTextSecondary)
                            .font(.body)
                    }
                }
                
                if isSearching {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                } else if !question.isEmpty {
                    Button(action: searchForAnswer) {
                        Image(systemName: "arrow.right.circle.fill")
                            .foregroundColor(.appNeonGreen)
                            .font(.title3)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .background(
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.appCardDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 14)
                            .stroke(Color.appNeonGreen.opacity(0.3), lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.5), radius: 8, x: 0, y: 2)
            )
            .padding(.horizontal, 20)
            
            // Answer display
            if !answerText.isEmpty {
                HStack {
                    Image(systemName: "lightbulb.fill")
                        .foregroundColor(.appNeonGreen)
                        .font(.body)
                    
                    Text(answerText)
                        .font(.body.weight(.medium))
                        .foregroundColor(.appTextPrimary)
                        .lineLimit(nil)
                    
                    Spacer()
                }
                .padding(16)
                .background(
                    RoundedRectangle(cornerRadius: 14)
                        .fill(Color.appCardDark)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(
                                    LinearGradient(
                                        colors: [Color.appLimeGreen.opacity(0.5), Color.appNeonGreen.opacity(0.5)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 2
                                )
                        )
                        .shadow(color: Color.appNeonGreen.opacity(0.3), radius: 8, x: 0, y: 4)
                )
                .padding(.horizontal, 20)
                .transition(.scale.combined(with: .opacity))
                
                // Flashcard created indicator
                if showFlashcardCreated {
                    HStack(spacing: 8) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.appNeonGreen)
                        Text("Flashcard created!")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.appNeonGreen)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.appNeonGreen.opacity(0.2))
                    )
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .padding(.bottom, 16)
    }
    
    private var documentContentSection: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                // Section header
                HStack {
                    Image(systemName: "doc.text.fill")
                        .font(.title3)
                        .foregroundColor(.appNeonGreen)
                    
                    Text("Document Content")
                        .font(.headline)
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    if isEditingDocument {
                        Button(action: saveDocumentChanges) {
                            Text("Done")
                                .font(.body.weight(.semibold))
                                .foregroundColor(.appNeonGreen)
                        }
                    } else {
                        Button(action: startEditing) {
                            Image(systemName: "pencil")
                                .font(.body)
                                .foregroundColor(.appTextSecondary)
                        }
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Document text
                if isEditingDocument {
                    TextEditor(text: $editedDocumentText)
                        .focused($isDocumentFieldFocused)
                        .font(.body)
                        .foregroundColor(.appTextPrimary)
                        .frame(minHeight: 300)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .onAppear {
                            UITextView.appearance().backgroundColor = .clear
                        }
                } else if let range = highlightedRange {
                    highlightedText(document.body, highlightRange: range)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                } else {
                    Text(document.body)
                        .font(.body)
                        .foregroundColor(.appTextPrimary)
                        .lineSpacing(6)
                        .padding(.horizontal, 20)
                        .padding(.bottom, 20)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.appCardDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 20)
                            .stroke(Color.appNeonGreen.opacity(0.25), lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.5), radius: 10, x: 0, y: 4)
            )
            .padding(20)
        }
    }
    
    private func highlightedText(_ text: String, highlightRange: Range<String.Index>) -> Text {
        let beforeRange = text.startIndex..<highlightRange.lowerBound
        let afterRange = highlightRange.upperBound..<text.endIndex
        
        return Text(text[beforeRange])
            .foregroundColor(.appTextSecondary)
            .font(.body) +
        Text(text[highlightRange])
            .foregroundColor(.appNeonGreen)
            .font(.body.bold()) +
        Text(text[afterRange])
            .foregroundColor(.appTextSecondary)
            .font(.body)
    }
    
    private func searchForAnswer() {
        guard !question.isEmpty else { return }
        
        isSearching = true
        answerText = ""
        highlightedRange = nil
        isQuestionFieldFocused = false
        
        let currentQuestion = question
        
        DispatchQueue.global(qos: .userInitiated).async {
            let answer = bert.findAnswer(for: currentQuestion, in: document.body)
            
            DispatchQueue.main.async {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                    if answer.base == document.body {
                        highlightedRange = answer.startIndex..<answer.endIndex
                        answerText = String(answer)
                    } else {
                        answerText = String(answer)
                        highlightedRange = nil
                    }
                    isSearching = false
                    
                    // Create flashcard if answer is valid
                    if !answerText.isEmpty && answerText != "No answer found" {
                        createFlashcard(question: currentQuestion, answer: answerText)
                    }
                    
                    // Update document question count
                    dataManager.incrementQuestionCount(for: document.id)
                }
            }
        }
    }
    
    private func createFlashcard(question: String, answer: String) {
        // Create flashcard with enhanced concept extraction
        dataManager.createFlashcard(
            documentId: document.id.uuidString,
            question: question,
            answer: answer
        )
        
        // Show brief confirmation
        showFlashcardCreated = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            withAnimation {
                showFlashcardCreated = false
            }
        }
    }
    
    private func startEditing() {
        editedDocumentText = document.body
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isEditingDocument = true
            highlightedRange = nil
            answerText = ""
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            isDocumentFieldFocused = true
        }
    }
    
    private func saveDocumentChanges() {
        document.body = editedDocumentText
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            isEditingDocument = false
        }
        isDocumentFieldFocused = false
    }
}

#Preview {
    NavigationView {
        DocumentDetailView(
            document: .constant(Document(
                title: "Sample Document",
                body: "The quick brown fox jumps over the lazy dog. This is a sample document for testing the question answering functionality."
            )),
            onDelete: {}
        )
    }
}
