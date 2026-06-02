//
//  PomodoroNotificationManager.swift
//  Pomodoro
//

import Foundation
import UserNotifications

final class PomodoroNotificationManager {
    static let shared = PomodoroNotificationManager()

    private init() {}

    func requestAuthorization() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error {
                print("Notification permission error: \(error.localizedDescription)")
                return
            }

            print("Notification permission granted: \(granted)")
        }
    }

    func sendTimerFinishedNotification(for completedSession: SessionType, nextSession: SessionType) {
        let content = UNMutableNotificationContent()
        content.title = title(for: completedSession)
        content.body = body(for: completedSession, nextSession: nextSession)
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("Notification scheduling error: \(error.localizedDescription)")
            }
        }
    }

    private func title(for session: SessionType) -> String {
        switch session {
        case .work:
            return "Pomodoro completed 🍅"
        case .shortBreak:
            return "Short break finished"
        case .longBreak:
            return "Long break finished"
        }
    }

    private func body(for completedSession: SessionType, nextSession: SessionType) -> String {
        switch completedSession {
        case .work:
            return nextSession == .longBreak
                ? "Great work. Time for a long break."
                : "Great work. Time for a short break."
        case .shortBreak, .longBreak:
            return "Break is over. Time to focus again."
        }
    }
}
