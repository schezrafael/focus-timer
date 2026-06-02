//
//  PomodoViewModel.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 30/05/26.
//

import Foundation
import UserNotifications
internal import Combine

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
final class PomodoViewModel: ObservableObject {
    @Published var currentSession: SessionType = .work
    @Published var timeRemaining: Int = 25 * 60
    @Published var isRunning: Bool = false
    @Published var completedPomodoros: Int = 0
    @Published private(set) var history: [PomodoroRecord] = []

    private let historyStore: PomodoroHistoryStore
    private var timer: Timer?
    
    let workDuration = 25 * 60
    let shortBreakDuration = 5 * 60
    let longBreakDuration = 15 * 60
    
    init(historyStore: PomodoroHistoryStore = PomodoroHistoryStore()) {

        self.historyStore = historyStore

        self.history = historyStore.load()

        self.completedPomodoros = history.filter { $0.sessionType == .work }.count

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

        Array(history.sorted { $0.completedAt > $1.completedAt }.prefix(10))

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
    }
    
    func startTimer() {
        guard !isRunning else { return }
        
        isRunning = true
        
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.tick()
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

        historyStore.save(history)

    }
    
    private func tick () {
        if timeRemaining > 0 {
            timeRemaining -= 1
        } else {
            moveToNextSession()
        }
    }
    
    private func moveToNextSession() {
        pauseTimer()
        
        let completedSession = currentSession
        let nextSession: SessionType
        
        //if completedSession == .work {
        //    completedPomodoros += 1
        //    nextSession = completedPomodoros.isMultiple(of: 4) ? .longBreak : .shortBreak
        //} else {
        //    nextSession = .work
        //}
        
        //currentSession = nextSession
        //timeRemaining = duration(for: nextSession)
        
        //PomodoroNotificationManager.shared.sendTimerFinishedNotification(
        //    for: completedSession,
        //    nextSession: nextSession
        //)
        
        if completedSession == .work {

            addCompletedPomodoroRecord()

            completedPomodoros = history.filter { $0.sessionType == .work }.count

            nextSession = completedPomodoros.isMultiple(of: 4) ? .longBreak : .shortBreak

        }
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

        historyStore.save(history)

    }
}
