//
//  Loading.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/11/25.
//

import SwiftUI

struct Loading: View {
    
    @State private var progress: Double = 0.0
    @State private var shouldShowCreateAccount: Bool = false

    @Environment(\.colorScheme) private var colorScheme

    private var loadingVideoName: String {
        colorScheme == .dark ? "loadinggifdark" : "loadinggiflight"
    }
    
    var body: some View {
        Group {
            if shouldShowCreateAccount {
                NavigationStack {
//                    CreateProfileView()
                }
                .navigationTitle("Create your Profile")
                .navigationBarTitleDisplayMode(.inline)
            } else {
                ZStack {
                    Image("onboardingbg")
                        .resizable()
                        .scaledToFill()
                        .ignoresSafeArea()

                    VStack {
                        ZStack {
                            Image(systemName: "dot.radiowaves.forward")
                                .symbolEffect(.variableColor.iterative.nonReversing)
                                .foregroundStyle(.accent)
                                .font(.system(size: 75))
                                .rotationEffect(.degrees(315))
                                .offset(x: -45, y: 45)
                            Image("canvaslogo")
                                .resizable()
                                .frame(width: 100, height: 100)
                                .cornerRadius(28)
                                .offset(x: 30, y: -45)

                        }
                        .padding(.bottom, 75)

                        Text("Please wait while we\nsync your classes")
                            .font(.title).bold()
                            .foregroundStyle(.textPrimary)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 16)

                        Text("This should only take a moment or two.")
                            .font(.headline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.textSecondary)
                            .padding(.horizontal, 24)
                            .padding(.bottom, 56)

                        ProgressView(value: progress)
                            .progressViewStyle(.linear)
                            .padding(.horizontal, 28)
                    }
                }
                .onAppear {
                    withAnimation(.linear(duration: 7.0)) {
                        progress += 0.1
                    }
                    DispatchQueue.main.asyncAfter(deadline: .now() + 7.0) {
                        shouldShowCreateAccount = true
                    }
                }
            }
        }
    }
}

#Preview {
    Loading()
}
