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
    let comment: String?
    let focusRating: Int?

    init(
        id: UUID = UUID(),
        completedAt: Date = Date(),
        duration: Int,
        sessionType: SessionType,
        comment: String? = nil,
        focusRating: Int? = nil
    ) {
        self.id = id
        self.completedAt = completedAt
        self.duration = duration
        self.sessionType = sessionType
        self.comment = comment
        self.focusRating = focusRating
    }
}
