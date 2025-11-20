//
//  ClassmateConnectApp.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/10/25.
//

import SwiftUI
import FirebaseCore
import FirebaseAuth

class AppDelegate: NSObject, UIApplicationDelegate {
    
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey : Any]? = nil) -> Bool {
        FirebaseApp.configure()
        print("Firebase is running 🚀🚀")
        return true
    }
    
}

@main
struct ClassmateConnectApp: App {
    
    // register app delegate for Firebase setup
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    var body: some Scene {
        WindowGroup {
            RootAppView()
        }
    }
}

struct RootAppView: View {
    @AppStorage("isAuthenticated") private var isAuthenticated: Bool = false

    var body: some View {
        Group {
            if isAuthenticated {
                AppTabView()
            } else {
                OnboardingFlow()
            }
        }
        .onAppear {
            // If Firebase already has a current user, treat them as authenticated
            if Auth.auth().currentUser != nil {
                isAuthenticated = true
            }
        }
    }
}
