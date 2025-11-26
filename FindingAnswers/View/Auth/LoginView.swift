/*
QuizMate - Login View

Abstract:
Modern dark gradient login screen with neon green accents.
*/

import SwiftUI

// MARK: - App Color Theme
extension Color {
    // Dark gradient backgrounds
    static var appDarkNavy: Color { Color(red: 0.11, green: 0.15, blue: 0.25) }
    static var appDarkTeal: Color { Color(red: 0.15, green: 0.25, blue: 0.30) }
    static var appMidTeal: Color { Color(red: 0.20, green: 0.35, blue: 0.40) }
    
    // Neon green accents
    static var appNeonGreen: Color { Color(red: 0.73, green: 0.98, blue: 0.40) }
    static var appLimeGreen: Color { Color(red: 0.60, green: 0.95, blue: 0.35) }
    
    // Card backgrounds
    static var appCardDark: Color { Color(red: 0.15, green: 0.20, blue: 0.30).opacity(0.6) }
    static var appGlassmorphism: Color { Color.white.opacity(0.1) }
    
    // Text colors
    static var appTextPrimary: Color { Color.white }
    static var appTextSecondary: Color { Color.white.opacity(0.7) }
    static var appTextTertiary: Color { Color.white.opacity(0.5) }
}

struct LoginView: View {
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showingRegister = false
    @State private var showError = false
    @State private var errorMessage = ""
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        ZStack {
            // Dark gradient background
            LinearGradient(
                colors: [Color.appDarkNavy, Color.appDarkTeal, Color.appMidTeal],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            // Glow effect
            RadialGradient(
                colors: [Color.appNeonGreen.opacity(0.6), Color.appLimeGreen.opacity(0.3), Color.clear],
                center: .center,
                startRadius: 0,
                endRadius: 200
            )
            .ignoresSafeArea()
            .blur(radius: 100)
            
            ScrollView {
                VStack(spacing: 30) {
                    Spacer(minLength: 60)
                    
                    // Logo and title
                    VStack(spacing: 20) {
                        Image("QuizMate")
                            .resizable()
                            .scaledToFit()
                            .frame(width: 150, height: 150)
                            .shadow(color: .appNeonGreen.opacity(0.5), radius: 20)
                        
                        Text("Your AI Study Companion")
                            .font(.title3)
                            .foregroundColor(.appTextSecondary)
                    }
                    .padding(.bottom, 20)
                    
                    // Login form
                    VStack(spacing: 16) {
                        // Email field
                        HStack {
                            Image(systemName: "envelope.fill")
                                .foregroundColor(.appNeonGreen)
                            CustomTextField(
                                placeholder: "Email",
                                text: $email,
                                textContentType: .emailAddress,
                                keyboardType: .emailAddress,
                                autocapitalization: .none
                            )
                        }
                        .padding()
                        .background(Color.appCardDark)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.appGlassmorphism, lineWidth: 1)
                        )
                        
                        // Password field
                        HStack {
                            Image(systemName: "lock.fill")
                                .foregroundColor(.appNeonGreen)
                            CustomSecureField(
                                placeholder: "Password",
                                text: $password,
                                textContentType: .password
                            )
                        }
                        .padding()
                        .background(Color.appCardDark)
                        .cornerRadius(16)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16)
                                .stroke(Color.appGlassmorphism, lineWidth: 1)
                        )
                        
                        // Login button
                        Button(action: login) {
                            HStack {
                                if authManager.isLoading {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .appDarkNavy))
                                } else {
                                    Text("Sign In")
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                LinearGradient(
                                    colors: [Color.appLimeGreen, Color.appNeonGreen],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .foregroundColor(.appDarkNavy)
                            .cornerRadius(16)
                            .shadow(color: .appNeonGreen.opacity(0.3), radius: 10, y: 5)
                        }
                        .disabled(authManager.isLoading || email.isEmpty || password.isEmpty)
                    }
                    .padding(.horizontal, 30)
                    
                    // Divider
                    HStack {
                        Rectangle()
                            .fill(Color.appTextTertiary)
                            .frame(height: 1)
                        Text("or")
                            .foregroundColor(.appTextSecondary)
                            .padding(.horizontal, 8)
                        Rectangle()
                            .fill(Color.appTextTertiary)
                            .frame(height: 1)
                    }
                    .padding(.horizontal, 30)
                    
                    // Social login buttons
                    VStack(spacing: 12) {
                        Button(action: signInWithApple) {
                            HStack {
                                Image(systemName: "applelogo")
                                Text("Continue with Apple")
                                    .font(.body.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.appCardDark)
                            .foregroundColor(.appTextPrimary)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.appGlassmorphism, lineWidth: 1)
                            )
                        }
                        
                        Button(action: signInWithGoogle) {
                            HStack {
                                Image(systemName: "g.circle.fill")
                                Text("Continue with Google")
                                    .font(.body.weight(.semibold))
                            }
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.appCardDark)
                            .foregroundColor(.appTextPrimary)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.appGlassmorphism, lineWidth: 1)
                            )
                        }
                    }
                    .padding(.horizontal, 30)
                    
                    // Register link
                    Button(action: { showingRegister = true }) {
                        HStack(spacing: 4) {
                            Text("Don't have an account?")
                                .foregroundColor(.appTextSecondary)
                            Text("Sign Up")
                                .foregroundColor(.appNeonGreen)
                                .fontWeight(.bold)
                        }
                    }
                    .padding(.top, 10)
                    
                    Spacer(minLength: 40)
                }
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
        .sheet(isPresented: $showingRegister) {
            RegisterView()
        }
    }
    
    private func login() {
        authManager.signIn(email: email, password: password) { result in
            switch result {
            case .success:
                break // Navigation handled by AuthenticationManager
            case .failure(let error):
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
    
    private func signInWithApple() {
        authManager.signInWithApple { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
    
    private func signInWithGoogle() {
        authManager.signInWithGoogle { result in
            switch result {
            case .success:
                break
            case .failure(let error):
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
}

// Custom TextField with gray placeholder
struct CustomTextField: UIViewRepresentable {
    let placeholder: String
    @Binding var text: String
    var textContentType: UITextContentType?
    var keyboardType: UIKeyboardType = .default
    var autocapitalization: UITextAutocapitalizationType = .sentences
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.delegate = context.coordinator
        textField.placeholder = placeholder
        textField.textContentType = textContentType
        textField.keyboardType = keyboardType
        textField.autocapitalizationType = autocapitalization
        textField.textColor = .white
        textField.tintColor = UIColor(Color.appNeonGreen)
        
        // Set placeholder color to gray
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: CustomTextField
        
        init(_ parent: CustomTextField) {
            self.parent = parent
        }
        
        func textFieldDidChangeSelection(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }
    }
}

// Custom SecureField with gray placeholder
struct CustomSecureField: UIViewRepresentable {
    let placeholder: String
    @Binding var text: String
    var textContentType: UITextContentType?
    
    func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.delegate = context.coordinator
        textField.placeholder = placeholder
        textField.textContentType = textContentType
        textField.isSecureTextEntry = true
        textField.textColor = .white
        textField.tintColor = UIColor(Color.appNeonGreen)
        
        // Set placeholder color to gray
        textField.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [NSAttributedString.Key.foregroundColor: UIColor.lightGray]
        )
        
        return textField
    }
    
    func updateUIView(_ uiView: UITextField, context: Context) {
        uiView.text = text
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UITextFieldDelegate {
        var parent: CustomSecureField
        
        init(_ parent: CustomSecureField) {
            self.parent = parent
        }
        
        func textFieldDidChangeSelection(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }
    }
}

#Preview {
    LoginView()
}
