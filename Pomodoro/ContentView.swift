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
            
            Text("Completed Pomodoros \(viewModel.completedPomodoros)")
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
        }
        .padding(30)
        .frame(minWidth: 450, minHeight: 320)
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
