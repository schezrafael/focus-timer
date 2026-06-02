//
//  PomodoViewModel.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 30/05/26.
//

import Foundation
import UserNotifications
internal import Combine

enum SessionType: String, CaseIterable, Identifiable {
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
    
    private var timer: Timer?
    
    let workDuration = 25 * 60
    let shortBreakDuration = 5 * 60
    let longBreakDuration = 15 * 60
    
    var timerText: String {
        let minutes = timeRemaining / 60
        let seconds = timeRemaining % 60
        return String(format: "%02d:%02d", minutes, seconds)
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
        
        if completedSession == .work {
            completedPomodoros += 1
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
}
