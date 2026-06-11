//
//  firstappleApp.swift
//  firstapple
//
//  Created by Aslı Arslan on 19/4/26.
//


import SwiftUI

@main
struct firstappleApp: App {
    @StateObject private var store = TaskStore()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
        }
    }
}
