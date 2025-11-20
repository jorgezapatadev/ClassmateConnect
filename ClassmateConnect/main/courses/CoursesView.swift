//
//  CoursesView.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/11/25.
//

import SwiftUI
import FirebaseAuth

struct CoursesView: View {
    @AppStorage("isAuthenticated") private var isAuthenticated: Bool = true
    @State private var numbers: [Int] = [1,4,5,67]
    var body: some View {
        NavigationStack {
            ZStack {
                Image("onboardingbg")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
            }
            .navigationTitle("Courses")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(role: .destructive) {
                        handleSignOut()
                    } label: {
                        Text("Log Out")
                    }
                }
            }
        }
    }

    // MARK: - Actions

    private func handleSignOut() {
        do {
            try Auth.auth().signOut()
            // Flip auth flag so the root view can show onboarding again
            isAuthenticated = false
        } catch {
            print("[CoursesView] Failed to sign out:", error)
        }
    }
}

#Preview {
    CoursesView()
}
