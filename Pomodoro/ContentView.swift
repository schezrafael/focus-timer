//
//  ContentView.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 30/05/26.
//

import SwiftUI

struct ContentView: View {
    
    @StateObject private var viewModel = PomodoroViewModel()
    @State private var completionComment = ""
    
    var body: some View {
        VStack(spacing: 24) {
            Text("Pomodoro Timer")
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
        .sheet(
            isPresented: Binding(
                get: { viewModel.recordAwaitingComment != nil },
                set: { isPresented in
                    if !isPresented {
                        viewModel.skipCommentForAwaitingRecord()
                    }
                }
            )
        ) {
            completionCommentSheet
        }
        .onChange(of: viewModel.recordAwaitingComment?.id) { _, newRecordID in
            if newRecordID != nil {
                completionComment = ""
            }
        }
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
                List(viewModel.recentHistory) { record in
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(record.sessionType.title)
                                .font(.subheadline)
                                .bold()
                            Text(record.completedAt.formatted(date: .abbreviated, time: .shortened))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            if let comment = record.comment, !comment.isEmpty {
                                Text(comment)
                                    .font(.caption)
                                    .foregroundStyle(.primary)
                                    .lineLimit(2)
                            }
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

    private var completionCommentSheet: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Pomodoro Completed")
                .font(.headline)

            Text("What did you work on?")
                .foregroundStyle(.secondary)

            TextEditor(text: $completionComment)
                .font(.body)
                .frame(minHeight: 120)
                .overlay {
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color.secondary.opacity(0.25))
                }

            HStack {
                Button("Skip") {
                    completionComment = ""
                    viewModel.skipCommentForAwaitingRecord()
                }

                Spacer()

                Button("Save") {
                    viewModel.saveCommentForAwaitingRecord(completionComment)
                    completionComment = ""
                }
                .buttonStyle(.borderedProminent)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
        .frame(width: 420)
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
