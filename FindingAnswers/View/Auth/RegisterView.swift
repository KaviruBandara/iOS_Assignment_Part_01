/*
QuizMate - Register View

Abstract:
User registration screen with validation.
*/

import SwiftUI

struct RegisterView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var authManager = AuthenticationManager.shared
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var showError = false
    @State private var errorMessage = ""
    @FocusState private var focusedField: Field?
    
    enum Field {
        case name, email, password, confirm
    }
    
    var isValidForm: Bool {
        !name.isEmpty && !email.isEmpty && password.count >= 6 && password == confirmPassword
    }
    
    var body: some View {
        NavigationView {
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
                        // Header
                        VStack(spacing: 16) {
                            Image("QuizMate")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 120, height: 120)
                                .shadow(color: .appNeonGreen.opacity(0.5), radius: 20)
                            
                            Text("Create Account")
                                .font(.system(size: 28, weight: .bold))
                                .foregroundColor(.appTextPrimary)
                            
                            Text("Your AI Study Companion")
                                .font(.subheadline)
                                .foregroundColor(.appTextSecondary)
                        }
                        .padding(.top, 40)
                        
                        // Form fields
                        VStack(spacing: 16) {
                            HStack {
                                Image(systemName: "person.fill")
                                    .foregroundColor(.appNeonGreen)
                                CustomTextFieldRegister(
                                    placeholder: "Full Name",
                                    text: $name,
                                    textContentType: .name
                                )
                            }
                            .padding()
                            .background(Color.appCardDark)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.appGlassmorphism, lineWidth: 1)
                            )
                            
                            HStack {
                                Image(systemName: "envelope.fill")
                                    .foregroundColor(.appNeonGreen)
                                CustomTextFieldRegister(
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
                            
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(.appNeonGreen)
                                CustomSecureFieldRegister(
                                    placeholder: "Password",
                                    text: $password,
                                    textContentType: .newPassword
                                )
                            }
                            .padding()
                            .background(Color.appCardDark)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.appGlassmorphism, lineWidth: 1)
                            )
                            
                            HStack {
                                Image(systemName: "lock.fill")
                                    .foregroundColor(.appNeonGreen)
                                CustomSecureFieldRegister(
                                    placeholder: "Confirm Password",
                                    text: $confirmPassword,
                                    textContentType: .newPassword
                                )
                            }
                            .padding()
                            .background(Color.appCardDark)
                            .cornerRadius(16)
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(Color.appGlassmorphism, lineWidth: 1)
                            )
                            
                            // Password requirements
                            if !password.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    PasswordRequirement(met: password.count >= 6, text: "At least 6 characters")
                                    PasswordRequirement(met: password == confirmPassword && !confirmPassword.isEmpty, text: "Passwords match")
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            
                            // Register button
                            Button(action: register) {
                                HStack {
                                    if authManager.isLoading {
                                        ProgressView()
                                            .progressViewStyle(CircularProgressViewStyle(tint: .appDarkNavy))
                                    } else {
                                        Text("Create Account")
                                            .font(.headline)
                                            .fontWeight(.semibold)
                                    }
                                }
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(
                                    LinearGradient(
                                        colors: isValidForm ? [Color.appLimeGreen, Color.appNeonGreen] : [Color.gray, Color.gray],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .foregroundColor(.appDarkNavy)
                                .cornerRadius(16)
                                .shadow(color: isValidForm ? .appNeonGreen.opacity(0.3) : .clear, radius: 10, y: 5)
                            }
                            .disabled(!isValidForm || authManager.isLoading)
                        }
                        .padding(.horizontal, 30)
                        
                        Spacer()
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .foregroundColor(.appNeonGreen)
                }
            }
        }
        .alert("Error", isPresented: $showError) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func register() {
        authManager.register(name: name, email: email, password: password) { result in
            switch result {
            case .success:
                // Show success message and redirect to login
                errorMessage = "Account created successfully! Please log in."
                showError = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    dismiss()
                }
            case .failure(let error):
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }
}

struct PasswordRequirement: View {
    let met: Bool
    let text: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: met ? "checkmark.circle.fill" : "circle")
                .foregroundColor(met ? .green : .white.opacity(0.5))
                .font(.caption)
            Text(text)
                .font(.caption)
                .foregroundColor(.white.opacity(0.9))
        }
    }
}

// Custom TextField with gray placeholder
struct CustomTextFieldRegister: UIViewRepresentable {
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
        var parent: CustomTextFieldRegister
        
        init(_ parent: CustomTextFieldRegister) {
            self.parent = parent
        }
        
        func textFieldDidChangeSelection(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }
    }
}

// Custom SecureField with gray placeholder
struct CustomSecureFieldRegister: UIViewRepresentable {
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
        var parent: CustomSecureFieldRegister
        
        init(_ parent: CustomSecureFieldRegister) {
            self.parent = parent
        }
        
        func textFieldDidChangeSelection(_ textField: UITextField) {
            parent.text = textField.text ?? ""
        }
    }
}

#Preview {
    RegisterView()
}
