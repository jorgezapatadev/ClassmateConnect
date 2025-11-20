//
//  CreateProfileView.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/11/25.
//

import SwiftUI
import PhotosUI
import FirebaseAuth
import FirebaseFirestore
import FirebaseStorage

struct CreateProfileView: View {
    
    // passed from school selection
    let domain: String
        
    @State private var displayName: String = ""
    @State private var email: String = ""
    @State private var major: String = ""
    @State private var graduationYear: String = ""
    @State private var password: String = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImage: UIImage? = nil
    @State private var showMainApp: Bool = false
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?

    @Environment(\.colorScheme) private var colorScheme
    private var borderColor: Color {
        colorScheme == .dark ? Color.white.opacity(0.22) : Color.black.opacity(0.12)
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Image("onboardingbg")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack {
                        Text("This information will be visible to your classmates")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.textSecondary)
                            .padding(.horizontal, 24)
                            .padding(.top, 92)
                        
                        // Profile image picker
                        VStack(spacing: 12) {
                            ZStack {
                                if let uiImage = selectedImage {
                                    Image(uiImage: uiImage)
                                        .resizable()
                                        .scaledToFill()
                                        .frame(width: 112, height: 112)
                                        .clipShape(Circle())
                                } else {
                                    Circle()
                                        .fill(.ultraThinMaterial)
                                        .frame(width: 112, height: 112)
                                        .overlay(
                                            Image(systemName: "person.crop.circle.fill")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 72, height: 72)
                                                .foregroundStyle(.textSecondary)
                                        )
                                        .overlay(
                                            Circle()
                                                .strokeBorder(borderColor, lineWidth: 1)
                                        )
                                }
                            }
                            .contentShape(Circle())
                            .overlay(alignment: .bottomTrailing) {
                                PhotosPicker(selection: $selectedItem, matching: .images) {
                                    Image(systemName: "camera.fill")
                                        .font(.footnote)
                                        .foregroundStyle(.white)
                                        .padding(8)
                                        .background(.accent, in: Circle())
                                        .overlay(
                                            Circle().stroke(.white.opacity(0.3), lineWidth: 1)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                            
                            Text("Add a profile photo")
                                .font(.subheadline)
                                .foregroundStyle(.secondary)
                        }
                        .padding(.top, 52)
                        
                        VStack(spacing: 16) {
                            
                            // Display Name
                            TextField("Full Name", text: $displayName)
                                .textContentType(.name)
                                .submitLabel(.next)
                                .textInputAutocapitalization(.words)
                                .autocorrectionDisabled(false)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .tint(.accent)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 100, style: .continuous)
                                        .strokeBorder(borderColor, lineWidth: 1)
                                )
                            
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

                                if !domain.isEmpty {
                                    Text("Use your school email ending with \(domain)")
                                        .font(.footnote)
                                        .foregroundStyle(.textSecondary)
                                        .padding(.horizontal, 8)
                                }
                            }
                            
                            // Major
                            TextField("Major", text: $major)
                                .textContentType(.none)
                                .submitLabel(.next)
                                .textInputAutocapitalization(.words)
                                .autocorrectionDisabled(false)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .tint(.accent)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 100, style: .continuous)
                                        .strokeBorder(borderColor, lineWidth: 1)
                                )
                            
                            // Expected Graduation Year
                            TextField("Expected Graduation Year", text: $graduationYear)
                                .keyboardType(.numberPad)
                                .submitLabel(.next)
                                .padding(.vertical, 12)
                                .padding(.horizontal, 14)
                                .tint(.accent)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 100, style: .continuous)
                                        .strokeBorder(borderColor, lineWidth: 1)
                                )
                            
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
                                    .foregroundStyle(.red)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 8)
                            }
                            Button {
                                Task {
                                    await handleCreateProfile()
                                }
                            } label: {
                                Text("Save & Continue")
                                    .font(.headline)
                                    .frame(width: 250, height: 56)
                                    .foregroundColor(.accent)
                            }
                            .buttonStyle(.glass)
                            .padding(.top, 60)
                            
                            // Login navigation
                            NavigationLink {
                                LoginView(domain: domain)
                            } label: {
                                Text("Already have an account? Log in")
                                    .font(.subheadline)
                                    .foregroundStyle(.accent)
                                    .padding(.top, 8)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 24)
                        .padding(.top, 16)
                        
                        Text("You can change this later in Settings.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 24)
                            .padding(.top, 8)
                            .padding(.bottom, 150)
                        
                        Spacer()
                    }
                    .onChange(of: selectedItem) { newValue in
                        guard let newValue else { return }
                        Task {
                            if let data = try? await newValue.loadTransferable(type: Data.self),
                               let image = UIImage(data: data) {
                                selectedImage = image
                            }
                        }
                    }
                }
                if isLoading {
                    Color.black.opacity(0.2)
                        .ignoresSafeArea()
                    ProgressView()
                }
            }
        }
        .onAppear {
            print("[CreateProfileView] onAppear with domain: \(domain)")
        }
        .fullScreenCover(isPresented: $showMainApp) {
            AppTabView()
        }
        .navigationTitle("Create your Profile")
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - Actions

extension CreateProfileView {
    @MainActor
    private func handleCreateProfile() async {
        // Clear previous error
        errorMessage = nil

        // Basic validation
        guard !displayName.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter your name."
            return
        }

        guard selectedImage != nil else {
            errorMessage = "Please add a profile photo."
            return
        }

        let trimmedEmail = email.trimmingCharacters(in: .whitespaces)
        guard !trimmedEmail.isEmpty else {
            errorMessage = "Please enter your email."
            return
        }

        let trimmedMajor = major.trimmingCharacters(in: .whitespaces)
        guard !trimmedMajor.isEmpty else {
            errorMessage = "Please enter your major."
            return
        }

        let trimmedGradYear = graduationYear.trimmingCharacters(in: .whitespaces)
        guard !trimmedGradYear.isEmpty else {
            errorMessage = "Please enter your expected graduation year."
            return
        }

        guard !password.isEmpty else {
            errorMessage = "Please choose a password."
            return
        }

        // Optional: domain check (if provided)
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
            // Create Auth user
            let authResult = try await Auth.auth().createUser(withEmail: email, password: password)
            let uid = authResult.user.uid

            // Prepare Firestore user data
            var userData: [String: Any] = [
                "displayName": displayName,
                "email": email.lowercased(),
                "major": major,
                "graduationYear": graduationYear,
                "schoolDomain": domain,
                "createdAt": FieldValue.serverTimestamp()
            ]

            // Upload profile image if available (non-fatal if this fails)
            if let image = selectedImage,
               let imageData = image.jpegData(compressionQuality: 0.8) {
                do {
                    let storageRef = Storage.storage().reference()
                        .child("userProfilePhotos/\(uid).jpg")

                    // Await upload completion
                    try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
                        storageRef.putData(imageData, metadata: nil) { _, error in
                            if let error = error {
                                continuation.resume(throwing: error)
                            } else {
                                continuation.resume(returning: ())
                            }
                        }
                    }

                    // Try to get download URL
                    let url: URL = try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<URL, Error>) in
                        storageRef.downloadURL { url, error in
                            if let error = error {
                                continuation.resume(throwing: error)
                            } else if let url = url {
                                continuation.resume(returning: url)
                            } else {
                                continuation.resume(throwing: NSError(
                                    domain: "CreateProfileView",
                                    code: -1,
                                    userInfo: [NSLocalizedDescriptionKey: "Missing download URL"]
                                ))
                            }
                        }
                    }

                    userData["photoURL"] = url.absoluteString
                } catch {
                    // Log and continue without blocking account creation
                    print("[CreateProfileView] Failed to upload profile image or fetch URL: \(error)")
                }
            }

            // Save user document in Firestore
            let db = Firestore.firestore()
            try await db.collection("users").document(uid).setData(userData, merge: true)

            // Navigate to main app
            showMainApp = true

        } catch {
            print("[CreateProfileView] Error creating user: \(error)")
            errorMessage = error.localizedDescription
        }
    }
}

#Preview {
    NavigationStack {
        CreateProfileView(domain: "colostate.edu")
    }
}
