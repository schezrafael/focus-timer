//
//  PomodoroHistoryStore.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 02/06/26.
//

import Foundation

final class PomodoroHistoryStore {
    private let storageKey = "pomodoro_history_records"
    private let userDefaults: UserDefaults

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }

    func load() -> [PomodoroRecord] {
        guard let data = userDefaults.data(forKey: storageKey) else {
            return []
        }

        do {
            return try JSONDecoder().decode([PomodoroRecord].self, from: data)
        } catch {
            print("Failed to load pomodoro history: \\(error)")
            return []
        }
    }

    func save(_ records: [PomodoroRecord]) {
        do {
            let data = try JSONEncoder().encode(records)
            userDefaults.set(data, forKey: storageKey)
        } catch {
            print("Failed to save pomodoro history: \\(error)")
        }
    }
}
