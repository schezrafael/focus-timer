//
//  PomodoroApp.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 30/05/26.
//

import SwiftUI

@main
struct PomodoroApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    PomodoroNotificationManager.shared.requestAuthorization()
                }
        }
    }
}
