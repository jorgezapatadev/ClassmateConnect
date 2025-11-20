//
//  OnboardingFlow.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/10/25.
//

import SwiftUI
import Combine
import FirebaseFirestore

// MARK: - Onboarding Flow

struct OnboardingFlow: View {
    @State private var page = 0
    @State private var modal: OnboardingModal? = nil

    private let pages: [OnboardingPageConfig] = [
        .init(
            illustrationImage: "onboardingimg1",
            title: "Join your classes instantly",
            description: "Pick your school and add the classes you’re taking this semester. Everything stays organized in one place.",
            buttonTitle: "Next"
        ),
        .init(
            illustrationImage: "onboardingimg1",
            title: "Chat with your classmates",
            description: "Each class gets its own group chat. Ask questions, share notes, and stay connected.",
            buttonTitle: "Next"
        ),
        .init(
            illustrationImage: "onboardingimg1",
            title: "Everything you need for the semester",
            description: "Messages, sections, and updates, organized by class. Nothing extra. No clutter. Just what you need.",
            buttonTitle: "Next"
        ),
        .init(
            illustrationImage: "onboardinglogo",
            title: "Classmate\nConnect",
            description: "A simple way to talk with your classmates",
            buttonTitle: "Get started"
        )
    ]
    
    // Single modal state to drive presentation
    enum OnboardingModal: Identifiable {
        case schoolSelection
        case createProfile(String)

        var id: String {
            switch self {
            case .schoolSelection:
                return "schoolSelection"
            case .createProfile(let domain):
                return "createProfile:\(domain)"
            }
        }
    }

    var body: some View {
        ZStack {
            Image("onboardingbg")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            TabView(selection: $page) {
                ForEach(Array(pages.enumerated()), id: \.offset) { idx, cfg in
                    OnboardingPage(config: cfg) {
                        if idx < pages.count - 1 {
                            withAnimation(.easeInOut) {
                                page = idx + 1
                            }
                        } else {
                            // Last page: open school selection
                            modal = .schoolSelection
                        }
                    }
                    .tag(idx)
                }
            }
            .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
        }
        .fullScreenCover(item: $modal) { item in
            switch item {
            case .schoolSelection:
                SchoolSelectionView { selectedSchool in
                    print("[OnboardingFlow] Selected domain: \(selectedSchool.domain)")
                    // Directly transition to create profile with the selected domain
                    modal = .createProfile(selectedSchool.domain)
                }
            case .createProfile(let domain):
                CreateProfileView(domain: domain)
                    .onAppear {
                        print("[OnboardingFlow] Presenting CreateProfileView with domain: \(domain)")
                    }
            }
        }
    }
}

// MARK: - School Models & ViewModel

struct SchoolOption: Identifiable {
    let id: String              // Firestore document ID
    let name: String
    let subtitle: String        // e.g. "Fort Collins, CO"
    let domain: String
}

final class SchoolSelectionViewModel: ObservableObject {
    @Published var schools: [SchoolOption] = []
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()

    init() {
        loadSchools()
    }

    func loadSchools() {
        isLoading = true
        errorMessage = nil

        db.collection("schools")
            .order(by: "name")
            .getDocuments { [weak self] snapshot, error in
                guard let self = self else { return }

                DispatchQueue.main.async {
                    self.isLoading = false

                    if let error = error {
                        self.errorMessage = error.localizedDescription
                        self.schools = []
                        return
                    }

                    guard let documents = snapshot?.documents else {
                        self.schools = []
                        return
                    }

                    self.schools = documents.compactMap { doc in
                        let data = doc.data()
                        guard let name = data["name"] as? String else { return nil }
                        let subtitle = data["location"] as? String ?? ""
                        let domain = data["domain"] as? String ?? ""
                        return SchoolOption(
                            id: doc.documentID,
                            name: name,
                            subtitle: subtitle,
                            domain: domain
                        )
                    }
                }
            }
    }
}

// MARK: - School Selection Screen

struct SchoolSelectionView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel = SchoolSelectionViewModel()
    let onSelect: (SchoolOption) -> Void

    var body: some View {
        ZStack {
            Image("onboardingbg")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            ScrollView {
                VStack {
                    Spacer(minLength: 0)

                    Image("onboardinglogo")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 200, maxHeight: 200)
                        .padding(.bottom, 16)
                        .padding(.top, 32)

                    Text("Select your school")
                        .font(.largeTitle).bold()
                        .foregroundStyle(.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 8)

                    Text("Choose the university you attend so we can show you the right classes.")
                        .font(.headline)
                        .foregroundStyle(.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 24)
                        .padding(.bottom, 32)

                    VStack(spacing: 16) {
                        if viewModel.isLoading {
                            ProgressView()
                                .tint(.accent)
                                .padding(.top, 8)
                        } else if let errorMessage = viewModel.errorMessage {
                            Text(errorMessage)
                                .font(.subheadline)
                                .foregroundStyle(.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        } else if viewModel.schools.isEmpty {
                            Text("No schools available yet.")
                                .font(.subheadline)
                                .foregroundStyle(.textSecondary)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, 24)
                        } else {
                            ForEach(viewModel.schools) { school in
                                Button {
                                    onSelect(school)
                                } label: {
                                    VStack(spacing: 4) {
                                        Text(school.name)
                                            .font(.headline)
                                            .foregroundColor(.accent)

                                        Text(school.subtitle)
                                            .font(.subheadline)
                                            .foregroundStyle(.textSecondary)
                                    }
                                    .frame(maxWidth: .infinity)
                                    .frame(height: 64)
                                }
                                .buttonStyle(.glass)
                                .padding(.horizontal, 32)
                            }
                        }
                    }
                    .padding(.bottom, 48)
                }
                .frame(maxWidth: .infinity)
            }
        }
    }
}

// MARK: - Page Config

struct OnboardingPageConfig: Identifiable {
    let id = UUID()
    let illustrationImage: String
    let title: String
    let description: String
    let buttonTitle: String
}

// MARK: - Single Page View

struct OnboardingPage: View {
    let config: OnboardingPageConfig
    let action: () -> Void

    var body: some View {
        VStack {
            Spacer(minLength: 0)

            Image(config.illustrationImage)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 320, maxHeight: 220)
                .padding(.bottom, 56)

            Text(config.title)
                .font(.largeTitle).bold()
                .foregroundStyle(.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)

            Text(config.description)
                .font(.headline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.textSecondary)
                .padding(.horizontal, 24)
                .padding(.bottom, 80)

            Button(action: action) {
                Text(config.buttonTitle)
                    .font(.headline)
                    .frame(width: 250, height: 56)
                    .foregroundColor(.accent)
            }
            .buttonStyle(.glass)

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea()
    }
}

// MARK: - Preview

struct OnboardingFlow_Previews: PreviewProvider {
    static var previews: some View {
        OnboardingFlow()
    }
}

