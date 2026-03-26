//
//  DiaryApp.swift
//  Diary
//
//  Created by Stanley Darmawan on 17/3/2026.
//

import SwiftUI
import SwiftData

@main
struct DiaryApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(for: StoredPhoto.self)
        }
    }
}
