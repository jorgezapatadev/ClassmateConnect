//
//  TabBar.swift
//  ClassmateConnect
//
//  Created by Jorge Zapata on 11/11/25.
//

import SwiftUI

struct AppTabView: View {
    @State private var search: String = ""
    @State private var showChooseClasses: Bool = false

    var body: some View {
        TabView {
            Tab("Courses", systemImage: "graduationcap") {
                CoursesView()
            }
            Tab("Messages", systemImage: "person.3") {
                MessagesView()
            }
            Tab("Profile", systemImage: "person") {
                ProfileView()
            }
        }
        .popover(isPresented: $showChooseClasses) {
            ChooseClassesView()
                .presentationCompactAdaptation(.sheet)
        }
        .onAppear(){
            if false {
                showChooseClasses = true
            }
        }
    }
}


#Preview {
    AppTabView()
}
