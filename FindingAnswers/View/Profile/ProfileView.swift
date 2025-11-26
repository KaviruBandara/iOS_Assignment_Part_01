/*
StudyPal AI - Profile View

Abstract:
User profile with settings, badges, and theme customization.
*/

import SwiftUI

struct ProfileView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var showingEditProfile = false
    @State private var showingSignOutAlert = false
    @AppStorage("appTheme") private var appTheme: String = "auto"
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = true
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Profile header
                    profileHeader
                    
                    // Stats summary
                    statsSection
                    
                    // Badges
                    badgesSection
                    
                    // Settings
                    settingsSection
                    
                    // Sign out
                    signOutButton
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
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundColor(.appNeonGreen)
                }
            }
        }
        .alert("Sign Out", isPresented: $showingSignOutAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Sign Out", role: .destructive) {
                authManager.signOut()
                dismiss()
            }
        } message: {
            Text("Are you sure you want to sign out?")
        }
    }
    
    private var profileHeader: some View {
        VStack(spacing: 16) {
            // Avatar
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.appLimeGreen, Color.appNeonGreen],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 100, height: 100)
                
                Text(authManager.currentUser?.name.prefix(1).uppercased() ?? "U")
                    .font(.system(size: 40, weight: .bold))
                    .foregroundColor(.appDarkNavy)
            }
            
            // Name and email
            VStack(spacing: 4) {
                Text(authManager.currentUser?.name ?? "User")
                    .font(.title2.bold())
                    .foregroundColor(.appTextPrimary)
                
                Text(authManager.currentUser?.email ?? "")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
            }
            
            // Edit button
            Button(action: { showingEditProfile = true }) {
                Text("Edit Profile")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.appNeonGreen)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 8)
                    .background(
                        Capsule()
                            .stroke(Color.appNeonGreen, lineWidth: 1.5)
                    )
            }
        }
        .padding()
        .frame(maxWidth: .infinity)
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
    
    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Stats")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            HStack(spacing: 16) {
                StatItem(
                    icon: "flame.fill",
                    value: "\(authManager.currentUser?.learningStreak ?? 0)",
                    label: "Day Streak",
                    color: .appNeonGreen
                )
                
                StatItem(
                    icon: "star.fill",
                    value: "\(authManager.currentUser?.badges.count ?? 0)",
                    label: "Badges",
                    color: .appLimeGreen
                )
                
                StatItem(
                    icon: "chart.line.uptrend.xyaxis",
                    value: "\(authManager.currentUser?.totalQuestions ?? 0)",
                    label: "Questions",
                    color: .appNeonGreen
                )
            }
        }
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
    
    private var badgesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Achievements")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            if let badges = authManager.currentUser?.badges, !badges.isEmpty {
                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                    ForEach(badges) { badge in
                        VStack(spacing: 8) {
                            Image(systemName: badge.icon)
                                .font(.title2)
                                .foregroundColor(.appNeonGreen)
                            
                            Text(badge.name)
                                .font(.caption2.bold())
                                .foregroundColor(.appTextPrimary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.appCardDark.opacity(0.5))
                        )
                    }
                }
            } else {
                Text("No badges earned yet. Keep learning!")
                    .font(.subheadline)
                    .foregroundColor(.appTextSecondary)
                    .padding()
            }
        }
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
    
    private var settingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Preferences")
                .font(.headline)
                .foregroundColor(.appTextPrimary)
            
            VStack(spacing: 0) {
                // Theme selector
                HStack {
                    Image(systemName: "paintbrush.fill")
                        .foregroundColor(.appNeonGreen)
                        .frame(width: 24)
                    
                    Text("Appearance")
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Menu {
                        Button(action: { appTheme = "light" }) {
                            Label("Light", systemImage: appTheme == "light" ? "checkmark" : "")
                        }
                        Button(action: { appTheme = "dark" }) {
                            Label("Dark", systemImage: appTheme == "dark" ? "checkmark" : "")
                        }
                        Button(action: { appTheme = "auto" }) {
                            Label("Auto", systemImage: appTheme == "auto" ? "checkmark" : "")
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Text(appTheme.capitalized)
                                .foregroundColor(.secondary)
                            Image(systemName: "chevron.up.chevron.down")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                }
                .padding()
                
                Divider()
                    .padding(.leading, 40)
                
                // Notifications (placeholder)
                HStack {
                    Image(systemName: "bell.fill")
                        .foregroundColor(.appNeonGreen)
                        .frame(width: 24)
                    
                    Text("Notifications")
                        .foregroundColor(.appTextPrimary)
                    
                    Spacer()
                    
                    Toggle("", isOn: $notificationsEnabled)
                        .labelsHidden()
                }
                .padding()
            }
        }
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
    
    private var signOutButton: some View {
        Button(action: { showingSignOutAlert = true }) {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("Sign Out")
                    .font(.body.weight(.semibold))
            }
            .foregroundColor(Color(red: 0.95, green: 0.40, blue: 0.40))
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.appCardDark)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color(red: 0.95, green: 0.40, blue: 0.40).opacity(0.5), lineWidth: 1)
                    )
            )
        }
    }
}

struct StatItem: View {
    let icon: String
    let value: String
    let label: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3.bold())
                .foregroundColor(.appTextPrimary)
            
            Text(label)
                .font(.caption2)
                .foregroundColor(.appTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.appCardDark.opacity(0.5))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.appNeonGreen.opacity(0.2), lineWidth: 1)
                )
        )
    }
}

#Preview {
    ProfileView()
}
