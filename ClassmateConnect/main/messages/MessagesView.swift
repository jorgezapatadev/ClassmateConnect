//
//  MessagesView.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/11/25.
//

import SwiftUI

struct MessagesView: View {
    var body: some View {
        NavigationStack {
            ZStack {
                Image("onboardingbg")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                // list here
            }
            .navigationTitle("Messages")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

#Preview {
    MessagesView()
}
