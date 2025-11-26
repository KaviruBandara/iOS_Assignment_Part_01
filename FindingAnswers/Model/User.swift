/*
StudyPal AI - User Model

Abstract:
User profile data model with authentication and personalization.
*/

import Foundation
import SwiftUI

struct User: Codable, Identifiable {
    var id: String = UUID().uuidString
    var name: String
    var email: String
    var avatarURL: String?
    var createdAt: Date = Date()
    var learningStreak: Int = 0
    var lastActiveDate: Date = Date()
    var totalDocuments: Int = 0
    var totalQuestions: Int = 0
    var totalFlashcards: Int = 0
    var badges: [Badge] = []
    var preferredTheme: AppTheme = .auto
    
    enum AppTheme: String, Codable {
        case light, dark, auto
    }
}

struct Badge: Codable, Identifiable {
    var id: String = UUID().uuidString
    var name: String
    var icon: String
    var description: String
    var earnedDate: Date
    var category: BadgeCategory
    
    enum BadgeCategory: String, Codable {
        case questions, documents, streak, mastery
    }
    
    static let availableBadges: [Badge] = [
        Badge(name: "Curious Learner", icon: "brain", description: "Asked 10+ questions", earnedDate: Date(), category: .questions),
        Badge(name: "Research Pro", icon: "doc.text.magnifyingglass", description: "Created 10 documents", earnedDate: Date(), category: .documents),
        Badge(name: "Study Streak", icon: "flame.fill", description: "7 days of consistent use", earnedDate: Date(), category: .streak),
        Badge(name: "Knowledge Master", icon: "star.fill", description: "Generated 50+ flashcards", earnedDate: Date(), category: .mastery),
        Badge(name: "Early Adopter", icon: "sparkles", description: "Joined StudyPal AI", earnedDate: Date(), category: .mastery)
    ]
}
