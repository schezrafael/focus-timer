//
//  ContentView.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 30/05/26.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var viewModel = PomodoViewModel()
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Pomodo Timer")
                .font(.largeTitle)
                .bold()
            
            HStack(spacing : 12){
                ForEach(SessionType.allCases){ session in
                    Button(session.title) {
                        viewModel.selectSession(session)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(color(for: session))
                }
            }
            
            Text(viewModel.timerText)
                .font(.system(size: 72, weight: .bold, design: .rounded))
                .monospacedDigit()
            
            VStack(spacing: 4) {
                Text("Completed Pomodoros \(viewModel.completedPomodoros)")
                Text("Today: \(viewModel.completedPomodorosToday)")
            }
            .foregroundStyle(.secondary)
            
            HStack(spacing: 12) {
                Button(viewModel.isRunning ? "Pause" : "Start"){
                    viewModel.startPauseTimer()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Reset") {
                    viewModel.resetTimer()
                }
                .buttonStyle(.bordered)
            }
            
            Divider()
            
            historySection
        }
        .padding(30)
        .frame(minWidth: 520, minHeight: 520)
    }
    
    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("History")
                    .font(.headline)
                Spacer()
                if !viewModel.history.isEmpty {
                    Button("Clear") {
                        viewModel.clearHistory()
                    }
                    .buttonStyle(.borderless)
                }
            }
            
            if viewModel.history.isEmpty {
                Text("No completed pomodoros yet.")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
            } else {
                List(viewModel.history.prefix(10)) { record in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(record.sessionType.title)
                                .font(.subheadline)
                                .bold()
                            Text(record.completedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        Spacer()
                        Text("\(record.duration / 60) min")
                            .foregroundStyle(.secondary)
                    }
                    .padding(.vertical, 4)
                }
                .frame(height: 180)
            }
        }
    }

    private func color (for session: SessionType) -> Color {
        switch session {
        case .work:
            return .red
        case .shortBreak:
            return.green
        case .longBreak:
            return .blue
        }
    }
}

#Preview {
    ContentView()
}
