/*
StudyPal AI - Flashcard Review View

Abstract:
Swipe-based flashcard review interface with flip animations.
*/

import SwiftUI

struct FlashcardReviewView: View {
    let flashcards: [Flashcard]
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var dataManager: DataManager
    
    @State private var currentIndex: Int = 0
    @State private var isFlipped: Bool = false
    @State private var offset: CGSize = .zero
    @State private var reviewedCount: Int = 0
    @State private var knownCount: Int = 0
    @State private var showingComplete: Bool = false
    
    var currentCard: Flashcard? {
        guard currentIndex < flashcards.count else { return nil }
        return flashcards[currentIndex]
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [Color.appDarkNavy, Color.appDarkTeal, Color.appMidTeal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                if flashcards.isEmpty {
                    // Empty state
                    VStack(spacing: 20) {
                        Image(systemName: "rectangle.portrait.on.rectangle.portrait.slash")
                            .font(.system(size: 60))
                            .foregroundColor(.appNeonGreen.opacity(0.6))
                        
                        Text("No Flashcards")
                            .font(.title2.bold())
                            .foregroundColor(.appTextPrimary)
                        
                        Text("Create flashcards by asking questions in your documents!")
                            .font(.body)
                            .foregroundColor(.appTextSecondary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                } else {
                    VStack(spacing: 20) {
                        // Progress bar
                        progressBar
                        
                        // Card stack
                        if let card = currentCard {
                            flashcardView(card: card)
                        } else {
                            completionView
                        }
                    
                    // Instructions
                    if currentCard != nil {
                        instructionsView
                    }
                    
                    // Action buttons
                    if currentCard != nil && !isFlipped {
                        Button(action: { withAnimation(.spring()) { isFlipped = true } }) {
                            HStack {
                                Image(systemName: "arrow.2.squarepath")
                                Text("Flip Card")
                                    .font(.headline)
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.appDarkNavy)
                            .padding(.horizontal, 30)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    colors: [Color.appLimeGreen, Color.appNeonGreen],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                            .shadow(color: .appNeonGreen.opacity(0.3), radius: 10, y: 5)
                        }
                    }
                    
                    if currentCard != nil && isFlipped {
                        actionButtons
                    }
                    }
                    .padding()
                }
            }
            .navigationTitle("Review Flashcards")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.appNeonGreen)
                }
            }
            .sheet(isPresented: $showingComplete) {
                ReviewCompleteView(
                    totalCards: flashcards.count,
                    knownCards: knownCount,
                    onDismiss: { dismiss() }
                )
            }
        }
    }
    
    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Card \(currentIndex + 1) of \(flashcards.count)")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.appTextPrimary)
                
                Spacer()
                
                HStack(spacing: 16) {
                    Label("\(knownCount)", systemImage: "checkmark.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appNeonGreen)
                    
                    Label("\(reviewedCount - knownCount)", systemImage: "arrow.clockwise.circle.fill")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.appLimeGreen)
                }
            }
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.appCardDark)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(
                            LinearGradient(
                                colors: [Color.appLimeGreen, Color.appNeonGreen],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * CGFloat(currentIndex) / CGFloat(max(flashcards.count - 1, 1)))
                }
            }
            .frame(height: 8)
        }
        .padding(.horizontal)
    }
    
    private func flashcardView(card: Flashcard) -> some View {
        ZStack {
            // Card back (answer)
            CardFace(text: card.answer, isAnswer: true)
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(
                    .degrees(isFlipped ? 0 : 180),
                    axis: (x: 0, y: 1, z: 0)
                )
            
            // Card front (question)
            CardFace(text: card.question, isAnswer: false)
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(
                    .degrees(isFlipped ? 180 : 0),
                    axis: (x: 0, y: 1, z: 0)
                )
        }
        .frame(maxWidth: .infinity)
        .frame(height: 400)
        .offset(offset)
        .rotationEffect(.degrees(Double(offset.width / 20)))
        .gesture(
            DragGesture()
                .onChanged { gesture in
                    offset = gesture.translation
                }
                .onEnded { gesture in
                    if abs(gesture.translation.width) > 100 {
                        // Swiped
                        let direction = gesture.translation.width > 0
                        handleSwipe(known: direction)
                    } else {
                        // Return to center
                        withAnimation(.spring()) {
                            offset = .zero
                        }
                    }
                }
        )
    }
    
    private var instructionsView: some View {
        HStack(spacing: 30) {
            HStack(spacing: 8) {
                Image(systemName: "arrow.left")
                    .foregroundColor(.appLimeGreen)
                Text("Need Review")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
            }
            
            HStack(spacing: 8) {
                Text("I Know This")
                    .font(.caption)
                    .foregroundColor(.appTextSecondary)
                Image(systemName: "arrow.right")
                    .foregroundColor(.appNeonGreen)
            }
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 20) {
            // Need revision button
            Button(action: { handleSwipe(known: false) }) {
                VStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.system(size: 40))
                    Text("Need Review")
                        .font(.caption.bold())
                }
                .foregroundColor(.appLimeGreen)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appCardDark)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appLimeGreen.opacity(0.5), lineWidth: 1)
                )
            }
            
            // Known button
            Button(action: { handleSwipe(known: true) }) {
                VStack(spacing: 8) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 40))
                    Text("I Know This")
                        .font(.caption.bold())
                }
                .foregroundColor(.appNeonGreen)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.appCardDark)
                .cornerRadius(16)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appNeonGreen.opacity(0.5), lineWidth: 1)
                )
            }
        }
        .padding(.horizontal)
    }
    
    private var completionView: some View {
        VStack(spacing: 24) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 80))
                .foregroundColor(.appNeonGreen)
            
            Text("Review Complete!")
                .font(.title.bold())
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 12) {
                HStack {
                    Text("Total Cards:")
                        .foregroundColor(.appTextSecondary)
                    Spacer()
                    Text("\(flashcards.count)")
                        .fontWeight(.bold)
                        .foregroundColor(.appTextPrimary)
                }
                
                HStack {
                    Text("Known:")
                        .foregroundColor(.appTextSecondary)
                    Spacer()
                    Text("\(knownCount)")
                        .fontWeight(.bold)
                        .foregroundColor(.appNeonGreen)
                }
                
                HStack {
                    Text("Need Review:")
                        .foregroundColor(.appTextSecondary)
                    Spacer()
                    Text("\(reviewedCount - knownCount)")
                        .fontWeight(.bold)
                        .foregroundColor(.appLimeGreen)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.appCardDark)
                    .shadow(color: Color.black.opacity(0.3), radius: 8, x: 0, y: 2)
            )
            
            Button(action: { dismiss() }) {
                Text("Done")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.appDarkNavy)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.appLimeGreen, Color.appNeonGreen],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: .appNeonGreen.opacity(0.3), radius: 10, y: 5)
            }
        }
        .padding()
    }
    
    private func handleSwipe(known: Bool) {
        guard var card = currentCard else { return }
        
        // Update flashcard
        card.markAsReviewed(known: known)
        dataManager.updateFlashcard(card)
        
        // Update counts
        reviewedCount += 1
        if known {
            knownCount += 1
        }
        
        // Animate card out
        withAnimation(.spring()) {
            offset = CGSize(width: known ? 500 : -500, height: 0)
        }
        
        // Move to next card
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            currentIndex += 1
            offset = .zero
            isFlipped = false
            
            if currentIndex >= flashcards.count {
                showingComplete = true
            }
        }
    }
}

struct CardFace: View {
    let text: String
    let isAnswer: Bool
    @Environment(\.colorScheme) var colorScheme
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.appCardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(
                            LinearGradient(
                                colors: isAnswer ? [Color.appNeonGreen, Color.appLimeGreen] : [Color.appLimeGreen, Color.appNeonGreen],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 3
                        )
                )
                .shadow(color: Color.black.opacity(0.6), radius: 16, x: 0, y: 6)
            
            VStack(spacing: 16) {
                Image(systemName: isAnswer ? "lightbulb.fill" : "questionmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundColor(isAnswer ? .appNeonGreen : .appLimeGreen)
                
                Text(isAnswer ? "Answer" : "Question")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.appTextSecondary)
                
                ScrollView {
                    Text(text)
                        .font(.title3)
                        .foregroundColor(.appTextPrimary)
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .padding()
        }
    }
}

struct ReviewCompleteView: View {
    let totalCards: Int
    let knownCards: Int
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "star.fill")
                .font(.system(size: 80))
                .foregroundColor(.appNeonGreen)
            
            Text("Great Job!")
                .font(.largeTitle.bold())
                .foregroundColor(.appTextPrimary)
            
            Text("You reviewed \(totalCards) flashcards")
                .font(.title3)
                .foregroundColor(.appTextSecondary)
            
            HStack(spacing: 40) {
                VStack {
                    Text("\(knownCards)")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.appNeonGreen)
                    Text("Known")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
                
                VStack {
                    Text("\(totalCards - knownCards)")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.appLimeGreen)
                    Text("To Review")
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
            }
            .padding()
            
            Button(action: onDismiss) {
                Text("Done")
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.appDarkNavy)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(
                        LinearGradient(
                            colors: [Color.appLimeGreen, Color.appNeonGreen],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .cornerRadius(12)
                    .shadow(color: .appNeonGreen.opacity(0.3), radius: 10, y: 5)
            }
            .padding(.horizontal)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                colors: [Color.appDarkNavy, Color.appDarkTeal, Color.appMidTeal],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
        )
    }
}

#Preview {
    FlashcardReviewView(flashcards: [
        Flashcard(documentId: "1", question: "What color is the fox?", answer: "Brown"),
        Flashcard(documentId: "1", question: "What does the fox do?", answer: "Jumps over the dog")
    ])
    .environmentObject(DataManager.shared)
}
