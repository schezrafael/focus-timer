//
//  PomodoroViewModel.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 30/05/26.
//

import Foundation
import Combine

enum SessionType: String, CaseIterable, Identifiable, Codable {
    case work
    case shortBreak
    case longBreak
    
    var id: String { rawValue }
    
    var title: String {
        switch self {
        case .work:
            return "Work"
        case .shortBreak:
            return "Short Break"
        case .longBreak:
            return "Long Break"
        }
    }
}

@MainActor
final class PomodoroViewModel: ObservableObject {
    @Published var currentSession: SessionType = .work
    @Published var timeRemaining: Int = 25 * 60
    @Published var isRunning: Bool = false
    @Published var completedPomodoros: Int = 0
    @Published private(set) var history: [PomodoroRecord] = []
    @Published private(set) var recordAwaitingReview: PomodoroRecord?

    private let historyStore: PomodoroHistoryStore
    private var timer: Timer?
    private var sessionEndDate: Date?
    
    let workDuration = 25 * 60
    let shortBreakDuration = 5 * 60
    let longBreakDuration = 15 * 60

    convenience init() {
        self.init(historyStore: PomodoroHistoryStore())
    }

    init(historyStore: PomodoroHistoryStore) {
        self.historyStore = historyStore
        history = historyStore.load().sorted { $0.completedAt > $1.completedAt }
        completedPomodoros = history.filter { $0.sessionType == .work }.count
    }
    
    var timerText: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var completedPomodorosToday: Int {
        history.filter { record in
            record.sessionType == .work &&
                Calendar.current.isDateInToday(record.completedAt)
        }.count
    }

    var recentHistory: [PomodoroRecord] {
        Array(history.prefix(10))
    }
    
    func startPauseTimer(){
        if isRunning{
            pauseTimer()
        } else {
            startTimer()
        }
    }
    
    func pauseTimer(){
        isRunning =  false
        timer?.invalidate()
        timer = nil
        sessionEndDate = nil
    }
    
    func startTimer() {
        guard !isRunning else { return }
        
        isRunning = true
        sessionEndDate = Date().addingTimeInterval(TimeInterval(timeRemaining))
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.tick()
            }
        }
    }
    
    func resetTimer() {
        pauseTimer()
        timeRemaining = duration(for: currentSession)
    }
    
    func selectSession(_ session: SessionType) {
        pauseTimer()
        currentSession = session
        timeRemaining = duration(for: session)
    }

    func clearHistory() {
        history = []
        completedPomodoros = 0
        recordAwaitingReview = nil
        historyStore.save(history)
    }

    func saveReviewForAwaitingRecord(comment: String, focusRating: Int) {
        guard (1...5).contains(focusRating) else { return }

        guard
            let record = recordAwaitingReview,
            let index = history.firstIndex(where: { $0.id == record.id })
        else {
            recordAwaitingReview = nil
            return
        }

        let trimmedComment = comment.trimmingCharacters(in: .whitespacesAndNewlines)
        history[index] = PomodoroRecord(
            id: record.id,
            completedAt: record.completedAt,
            duration: record.duration,
            sessionType: record.sessionType,
            comment: trimmedComment.isEmpty ? nil : trimmedComment,
            focusRating: focusRating
        )

        recordAwaitingReview = nil
        historyStore.save(history)
    }
    
    private func tick () {
        guard let sessionEndDate else {
            pauseTimer()
            return
        }

        timeRemaining = max(0, Int(ceil(sessionEndDate.timeIntervalSinceNow)))

        if timeRemaining == 0 {
            moveToNextSession()
        }
    }
    
    private func moveToNextSession() {
        pauseTimer()
        
        let completedSession = currentSession
        let nextSession: SessionType
        
        if completedSession == .work {
            addCompletedPomodoroRecord()
            completedPomodoros = history.filter { $0.sessionType == .work }.count
            nextSession = completedPomodoros.isMultiple(of: 4) ? .longBreak : .shortBreak
        } else {
            nextSession = .work
        }
        
        currentSession = nextSession
        timeRemaining = duration(for: nextSession)
        
        PomodoroNotificationManager.shared.sendTimerFinishedNotification(
            for: completedSession,
            nextSession: nextSession
        )
    }
    
    private func duration(for session: SessionType) -> Int {
        switch session {
        case .work:
            return workDuration
        case .shortBreak:
            return shortBreakDuration
        case .longBreak:
            return longBreakDuration
        }
    }

    private func addCompletedPomodoroRecord() {
        let record = PomodoroRecord(
            duration: workDuration,
            sessionType: .work
        )

        history.insert(record, at: 0)
        recordAwaitingReview = record
        historyStore.save(history)
    }
}
