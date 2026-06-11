//
//  ContentView.swift
//  firstapple
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        TabView {
            TaskListView()
                .tabItem {
                    Label("Görevler", systemImage: "list.bullet")
                }
            CalendarView()
                .tabItem {
                    Label("Takvim", systemImage: "calendar")
                }
        }
    }
}
