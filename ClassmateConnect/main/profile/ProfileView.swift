//
//  ProfileView.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/11/25.
//

import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Image("onboardingbg")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                // profile stuff here
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    ProfileView()
}
