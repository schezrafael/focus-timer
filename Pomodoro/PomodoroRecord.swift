//
//  PomodoroRecord.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 02/06/26.
//

import Foundation

struct PomodoroRecord: Identifiable, Codable, Equatable {
    let id: UUID
    let completedAt: Date
    let duration: Int
    let sessionType: SessionType

    init(
        id: UUID = UUID(),
        completedAt: Date = Date(),
        duration: Int,
        sessionType: SessionType
    ) {
        self.id = id
        self.completedAt = completedAt
        self.duration = duration
        self.sessionType = sessionType
    }
}
