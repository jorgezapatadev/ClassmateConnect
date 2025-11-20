import SwiftUI
import FirebaseAuth

struct LoginView: View {
    
    // passed from school selection
    let domain: String

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showMainApp: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    @AppStorage("isAuthenticated") private var isAuthenticated: Bool = false

    @Environment(\.colorScheme) private var colorScheme
    private var borderColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.22) : Color.black.opacity(0.12)
    }
    var body: some View {
        ZStack {
            Image("onboardingbg")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()
            
            ScrollView {
                VStack {
                    VStack(spacing: 16) {
                        Image("logorounded")
                            .resizable()
                            .frame(width: 100, height: 100)
                            .padding(.top, 100)
                        
                        // Email (ONLY WITHOUT CANVAS INTEGRATION)
                        VStack(alignment: .leading, spacing: 6) {
                            TextField("Email", text: $email)
                                .textContentType(.none)
                                .submitLabel(.next)
                                .textInputAutocapitalization(.never)
                                .keyboardType(.emailAddress)
                                .autocorrectionDisabled(true)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .tint(.accent)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 100, style: .continuous)
                                        .strokeBorder(borderColor, lineWidth: 1)
                                )
                                .padding(.top, 100)

                            if !domain.isEmpty {
                                Text("Use your school email ending with \(domain)")
                                    .font(.footnote)
                                    .foregroundStyle(.textSecondary)
                                    .padding(.horizontal, 8)
                            }
                        }
                        
                        // Password (secured)
                        SecureField("Password", text: $password)
                            .textContentType(.password)
                            .submitLabel(.done)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled(true)
                            .padding(.vertical, 12)
                            .padding(.horizontal, 14)
                            .tint(.accent)
                            .overlay(
                                RoundedRectangle(cornerRadius: 100, style: .continuous)
                                    .strokeBorder(borderColor, lineWidth: 1)
                            )
                        
                        if let errorMessage {
                            Text(errorMessage)
                                .font(.footnote)
                                .foregroundColor(.red)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 8)
                        }
                        
                        Button {
                            Task {
                                await handleLogin()
                            }
                        } label: {
                            Text("Log In")
                                .font(.headline)
                                .frame(width: 250, height: 56)
                                .foregroundColor(.accent)
                        }
                        .buttonStyle(.glass)
                        .padding(.top, 40)
                        
                        // Login navigation
                        NavigationLink {
                            CreateProfileView(domain: domain)
                        } label: {
                            Text("Don't have an account? Create one!")
                                .font(.subheadline)
                                .foregroundStyle(.accent)
                                .padding(.top, 8)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 16)
                    
                    Spacer(minLength: 0)
                }
            }
            if isLoading {
                Color.black.opacity(0.2)
                    .ignoresSafeArea()
                ProgressView()
            }
        }
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            LoginView(domain: "CSU")
        }
    }
}

// MARK: - Actions

extension LoginView {
    @MainActor
    private func handleLogin() async {
        // Clear previous error
        errorMessage = nil

        // Basic validation
        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        guard !trimmedEmail.isEmpty else {
            errorMessage = "Please enter your email."
            return
        }

        guard !password.isEmpty else {
            errorMessage = "Please enter your password."
            return
        }

        // Optional: enforce school domain
        if !domain.isEmpty {
            let requiredSuffix = "@" + domain.lowercased()
            if !trimmedEmail.lowercased().hasSuffix(requiredSuffix) {
                errorMessage = "Please use your school email ending with \(domain)."
                return
            }
        }

        isLoading = true
        defer { isLoading = false }

        do {
            let result = try await Auth.auth().signIn(withEmail: trimmedEmail, password: password)
            print("[LoginView] Signed in as uid: \(result.user.uid)")
            isAuthenticated = true
            showMainApp = true
            // Dismiss keyboard if still up
            #if canImport(UIKit)
            UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
            #endif
        } catch {
            print("[LoginView] Sign in failed: \(error)")
            errorMessage = error.localizedDescription
        }
    }
}

extension View {
    func glass() -> some View {
        self.background(
            Color.white.opacity(0.25)
                .blur(radius: 10)
                .background(.ultraThinMaterial)
        )
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.white.opacity(0.1), radius: 10, x: 0, y: 0)
    }
}
