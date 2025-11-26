/*
StudyPal AI - Dashboard View

Abstract:
Main dashboard with analytics, progress tracking, and motivational elements.
*/

import SwiftUI

struct DashboardView: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @StateObject private var dataManager = DataManager.shared
    @State private var showingProfile = false
    @State private var showingCamera = false
    @State private var showingAddDocument = false
    @State private var showingFlashcardReview = false
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Welcome header
                    welcomeHeader
                    
                    // Stats cards
                    statsGrid
                    
                    // Learning streak
                    streakCard
                    
                    // Badges section
                    badgesSection
                    
                    // Motivational quote
                    motivationalCard
                    
                    // Quick actions
                    quickActions
                }
                .padding()
            }
            .background(
                LinearGradient(
                    colors: [Color.appDarkNavy, Color.appDarkTeal, Color.appMidTeal],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
            )
            .navigationTitle("Dashboard")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingProfile = true }) {
                        Image(systemName: "person.circle.fill")
                            .font(.title2)
                            .foregroundColor(.appNeonGreen)
                    }
                }
            }
            .sheet(isPresented: $showingProfile) {
                ProfileView()
            }
        }
    }
    
    private var masteryRateText: String {
        let flashcards = dataManager.flashcards
        guard !flashcards.isEmpty else { return "0%" }
        
        let masteredCount = flashcards.filter { $0.isKnown }.count
        let percentage = Int((Double(masteredCount) / Double(flashcards.count)) * 100)
        return "\(percentage)%"
    }
    
    private var welcomeHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("Welcome back,")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                
                Text(authManager.currentUser?.name ?? "Student")
                    .font(.title.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text("Let's continue learning! 👋")
                    .font(.subheadline)
                    .foregroundColor(.appNeonGreen)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.appCardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appNeonGreen.opacity(0.3), lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.5), radius: 12, x: 0, y: 4)
        )
    }
    
    private var statsGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 16) {
            StatCard(
                icon: "doc.text.fill",
                title: "Documents",
                value: "\(authManager.currentUser?.totalDocuments ?? 0)",
                color: .appNeonGreen
            )
            
            StatCard(
                icon: "questionmark.circle.fill",
                title: "Questions",
                value: "\(authManager.currentUser?.totalQuestions ?? 0)",
                color: .appLimeGreen
            )
            
            StatCard(
                icon: "rectangle.portrait.on.rectangle.portrait.fill",
                title: "Flashcards",
                value: "\(authManager.currentUser?.totalFlashcards ?? 0)",
                color: .appNeonGreen
            )
            
            StatCard(
                icon: "star.fill",
                title: "Mastery Rate",
                value: masteryRateText,
                color: .appLimeGreen
            )
        }
    }
    
    private var streakCard: some View {
        HStack(spacing: 16) {
            Image(systemName: "flame.fill")
                .font(.system(size: 40))
                .foregroundColor(.appNeonGreen)
            
            VStack(alignment: .leading, spacing: 4) {
                Text("\(authManager.currentUser?.learningStreak ?? 0) Day Streak")
                    .font(.title2.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text("Keep it up! You're doing great!")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
            }
            
            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.appCardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appNeonGreen.opacity(0.4), lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.5), radius: 12, x: 0, y: 4)
        )
    }
    
    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Achievements")
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(authManager.currentUser?.badges ?? []) { badge in
                        BadgeCard(badge: badge)
                    }
                    
                    // Locked badges
                    ForEach(Badge.availableBadges.filter { availableBadge in
                        !(authManager.currentUser?.badges.contains(where: { $0.name == availableBadge.name }) ?? false)
                    }) { badge in
                        LockedBadgeCard(badge: badge)
                    }
                }
            }
        }
    }
    
    private var motivationalCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.title)
                .foregroundColor(.yellow)
            
            Text("Every page you scan brings you closer to mastery!")
                .font(.body)
                .foregroundColor(.appTextPrimary)
                .multilineTextAlignment(.center)
            
            Text("- StudyPal AI")
                .font(.caption)
                .foregroundColor(.appTextSecondary)
                .italic()
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.appCardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appNeonGreen.opacity(0.25), lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.4), radius: 8, x: 0, y: 4)
        )
    }
    
    private var quickActions: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Actions")
                .font(.title2.bold())
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 12) {
                QuickActionButton(
                    icon: "camera.fill",
                    title: "Scan Document",
                    subtitle: "Capture text from images",
                    color: .appNeonGreen
                ) {
                    showingCamera = true
                }
                
                QuickActionButton(
                    icon: "rectangle.portrait.on.rectangle.portrait.fill",
                    title: "Review Flashcards",
                    subtitle: "Test your knowledge",
                    color: .appLimeGreen
                ) {
                    showingFlashcardReview = true
                }
                
                QuickActionButton(
                    icon: "plus.circle.fill",
                    title: "New Document",
                    subtitle: "Create manually",
                    color: .appNeonGreen
                ) {
                    showingAddDocument = true
                }
            }
            .sheet(isPresented: $showingCamera) {
                CameraView()
                    .environmentObject(dataManager)
            }
            .sheet(isPresented: $showingAddDocument) {
                AddDocumentView()
                    .environmentObject(dataManager)
            }
            .sheet(isPresented: $showingFlashcardReview) {
                if let firstSet = dataManager.getFlashcardSets().first {
                    FlashcardReviewView(flashcards: firstSet.flashcards)
                        .environmentObject(dataManager)
                } else {
                    NoFlashcardsView()
                }
            }
        }
    }
}

struct StatCard: View {
    let icon: String
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.title)
                .foregroundColor(color)
            
            Text(value)
                .font(.title.bold())
                .foregroundColor(.appTextPrimary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.appCardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.appNeonGreen.opacity(0.25), lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.5), radius: 12, x: 0, y: 4)
        )
    }
}

struct BadgeCard: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: badge.icon)
                .font(.system(size: 30))
                .foregroundColor(.appNeonGreen)
            
            Text(badge.name)
                .font(.caption.bold())
                .foregroundColor(.appTextPrimary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 100, height: 100)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appCardDark)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.appNeonGreen.opacity(0.5), lineWidth: 2)
                )
                .shadow(color: Color.appNeonGreen.opacity(0.3), radius: 8, x: 0, y: 2)
        )
    }
}

struct LockedBadgeCard: View {
    let badge: Badge
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: "lock.fill")
                .font(.system(size: 30))
                .foregroundColor(.appTextTertiary)
            
            Text(badge.name)
                .font(.caption.bold())
                .foregroundColor(.appTextSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 100, height: 100)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appCardDark.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.appTextTertiary, style: StrokeStyle(lineWidth: 1.5, dash: [5]))
                )
                .shadow(color: Color.black.opacity(0.3), radius: 6, x: 0, y: 3)
        )
    }
}

struct QuickActionButton: View {
    let icon: String
    let title: String
    let subtitle: String
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title2)
                    .foregroundColor(color)
                    .frame(width: 44, height: 44)
                    .background(color.opacity(0.1))
                    .cornerRadius(10)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.body.bold())
                        .foregroundColor(.appTextPrimary)
                    
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.appTextSecondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.appTextSecondary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.appCardDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.appNeonGreen.opacity(0.3), lineWidth: 1.5)
                    )
                    .shadow(color: Color.black.opacity(0.5), radius: 8, x: 0, y: 4)
            )
        }
    }
}

struct NoFlashcardsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "rectangle.portrait.on.rectangle.portrait.slash")
                    .font(.system(size: 60))
                    .foregroundColor(.secondary)
                
                Text("No Flashcards Yet")
                    .font(.title2.bold())
                
                Text("Ask questions in your documents to create flashcards automatically!")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                Button("Got It") {
                    dismiss()
                }
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal, 30)
                .padding(.vertical, 12)
                .background(Color.blue)
                .cornerRadius(12)
            }
            .padding()
            .navigationTitle("Review Flashcards")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

#Preview {
    DashboardView()
}
