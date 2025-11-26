/*
StudyPal AI - Flashcard Model

Abstract:
Flashcard data model for storing question-answer pairs.
*/

import Foundation

struct Flashcard: Codable, Identifiable {
    var id: String = UUID().uuidString
    var documentId: String
    var question: String
    var answer: String
    var createdAt: Date = Date()
    var lastReviewed: Date?
    var reviewCount: Int = 0
    var isKnown: Bool = false
    var needsRevision: Bool = false
    var confidence: Double = 0.0 // 0.0 to 1.0
    
    mutating func markAsReviewed(known: Bool) {
        lastReviewed = Date()
        reviewCount += 1
        isKnown = known
        needsRevision = !known
        
        // Update confidence based on review history
        if known {
            confidence = min(1.0, confidence + 0.2)
        } else {
            confidence = max(0.0, confidence - 0.1)
        }
    }
}

struct FlashcardSet: Identifiable {
    var id: String
    var documentTitle: String
    var flashcards: [Flashcard]
    var totalReviews: Int {
        flashcards.reduce(0) { $0 + $1.reviewCount }
    }
    var masteredCount: Int {
        flashcards.filter { $0.isKnown }.count
    }
    var needsRevisionCount: Int {
        flashcards.filter { $0.needsRevision }.count
    }
}
