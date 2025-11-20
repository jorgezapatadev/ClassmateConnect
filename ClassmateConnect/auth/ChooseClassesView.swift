//
//  ChooseClassesView.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/11/25.
//

import SwiftUI

struct ChooseClassesView: View {
    
    @State private var classes: [ClassItem] = [
            .init(title: "Introduction to Managerial Accounting", code: "ACT 220", professor: "Dr. Paul", isSelected: true),
            .init(title: "Ethics in Contemporary Organizations", code: "BUS 220", professor: "Prof. Becker", isSelected: true),
            .init(title: "Application Design & Development", code: "CIS 240", professor: "Dr. Kinnett", isSelected: true),
            .init(title: "Data Preparation for Business Analysts", code: "CIS 310", professor: "Prof. Abnudabi", isSelected: true),
            .init(title: "Marketing", code: "MKT 300", professor: "Prof. Kuhnen", isSelected: true)
        ]
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme
    private var glassBorder: Color {
        colorScheme == .dark ? Color.white.opacity(0.22) : Color.black.opacity(0.12)
    }
    private var glassShadow: Color {
        colorScheme == .dark ? Color.black.opacity(0.35) : Color.black.opacity(0.12)
    }
    
    var body: some View {
        NavigationStack {
            ZStack {
                Image("onboardingbg")
                    .resizable()
                    .scaledToFill()
                    .ignoresSafeArea()
                
                ZStack {
                    // Subtle blurred sheet over the onboarding background
                    Rectangle()
                        .fill(.ultraThinMaterial)
                        .ignoresSafeArea()
                        .overlay(
                            Rectangle()
                                .stroke(glassBorder, lineWidth: 1)
                                .blendMode(.overlay)
                        )
                        .shadow(color: glassShadow, radius: 20, x: 0, y: 10)

                    VStack(spacing: 16) {
                        
                        // List of class “cards”
                        ScrollView(showsIndicators: false) {
                            VStack(spacing: 18) {
                            
                            // Subtitle
                            Text("Don’t worry, you can always edit your\ndisplayed classes later!")
                                .font(.system(size: 16, weight: .regular))
                                .multilineTextAlignment(.center)
                                .foregroundStyle(.secondary)
                                .padding(.top, 80)
                                
                                ForEach($classes) { $item in
                                    ClassRow(item: $item)
                                }
                                // Bottom save button inside scroll content
                                VStack(spacing: 10) {
                                    Divider()
                                        .background(Color.primary.opacity(0.1))

                                    Button {
                                        dismiss()
                                    } label: {
                                        Text("Save & Continue")
                                            .font(.headline)
                                            .frame(width: 250, height: 56)
                                            .foregroundColor(.accent)
                                    }
                                    .buttonStyle(.glass)
                                    .padding(.top, 20)
                                }
                                .padding(.top, 8)
                                .padding(.bottom, 24)
                            }
                            .padding(.top, 8)
                            .padding(.horizontal, 20)
                            .padding(.bottom, 80)
                        }
                    }
                    // Pin everything to the top
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }
            }
            .navigationTitle("Choose Classes")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private struct ClassRow: View {
    @Binding var item: ClassItem

    @Environment(\.colorScheme) private var colorScheme
    private var glassBorder: Color { colorScheme == .dark ? Color.white.opacity(0.22) : Color.black.opacity(0.12) }
    private var glassShadow: Color { colorScheme == .dark ? Color.black.opacity(0.35) : Color.black.opacity(0.12) }

    var body: some View {
        Button {
            item.isSelected.toggle()
        } label: {
            HStack(alignment: .center, spacing: 14) {
                CheckBadge(selected: item.isSelected)

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.primary)
                        .multilineTextAlignment(.leading)

                    Text("\(item.code) - \(item.professor)")
                        .font(.system(size: 15, weight: .regular))
                        .foregroundStyle(.secondary)
                }

                Spacer(minLength: 0)
            }
            .padding(.vertical, 18)
            .padding(.horizontal, 16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(glassBorder, lineWidth: 1)
                    .blendMode(.overlay)
            )
            .shadow(color: glassShadow, radius: 16, x: 0, y: 8)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Left check badge

private struct CheckBadge: View {
    let selected: Bool

    var body: some View {
        ZStack {
            if selected {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Color.green.gradient)
                    .frame(width: 32, height: 32)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.15), lineWidth: 0)
                    )
                    .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
            } else {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .frame(width: 32, height: 32)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color.white.opacity(0.25), lineWidth: 1)
                            .blendMode(.overlay)
                    )
                    .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 2)
            }

            if selected {
                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
            }
        }
        .accessibilityElement()
        .accessibilityLabel(selected ? "Selected" : "Not selected")
    }
}

// MARK: - Model

struct ClassItem: Identifiable {
    let id = UUID()
    var title: String
    var code: String
    var professor: String
    var isSelected: Bool
}

// MARK: - Preview

#Preview {
    ChooseClassesView()
}

