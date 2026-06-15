//
//  PomodoroApp.swift
//  Pomodoro
//
//  Created by Rafael Fernandez Sanchez on 30/05/26.
//

import SwiftUI

@main
struct PomodoroApp: App {
    @StateObject private var viewModel = PomodoroViewModel()

    var body: some Scene {
        WindowGroup("Pomodoro", id: "pomodoro") {
            ContentView(viewModel: viewModel)
                .onAppear {
                    PomodoroNotificationManager.shared.requestAuthorization()
                }
        }
        .defaultLaunchBehavior(.suppressed)

        MenuBarExtra {
            MenuBarPomodoroView(viewModel: viewModel)
                .onAppear {
                    PomodoroNotificationManager.shared.requestAuthorization()
                }
        } label: {
            Label(viewModel.timerText, systemImage: viewModel.isRunning ? "timer" : "timer.circle")
        }
        .menuBarExtraStyle(.window)
    }
}

struct MenuBarPomodoroView: View {
    @ObservedObject var viewModel: PomodoroViewModel

    @Environment(\.openWindow) private var openWindow
    @State private var completionComment = ""
    @State private var focusRating: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            if viewModel.recordAwaitingReview != nil {
                reviewSection
            } else {
                timerSection
                Divider()
                footerSection
            }
        }
        .padding(18)
        .frame(width: 280)
        .onChange(of: viewModel.recordAwaitingReview?.id) { _, newRecordID in
            if newRecordID != nil {
                completionComment = ""
                focusRating = nil
            }
        }
    }

    private var timerSection: some View {
        VStack(spacing: 14) {
            VStack(spacing: 6) {
                Text(viewModel.currentSession.title)
                    .font(.headline)

                Text(viewModel.timerText)
                    .font(.system(size: 44, weight: .bold, design: .rounded))
                    .monospacedDigit()
            }
            .frame(maxWidth: .infinity)

            Button(viewModel.isRunning ? "Stop" : "Start") {
                viewModel.startPauseTimer()
            }
            .buttonStyle(.borderedProminent)
            .controlSize(.large)
            .frame(maxWidth: .infinity)
        }
    }

    private var footerSection: some View {
        HStack(spacing: 10) {
            Button("Open") {
                openWindow(id: "pomodoro")
            }
            .frame(maxWidth: .infinity)

            Button("Quit") {
                NSApplication.shared.terminate(nil)
            }
            .frame(maxWidth: .infinity)
        }
    }

    private var reviewSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Pomodoro Completed")
                .font(.headline)

            VStack(alignment: .leading, spacing: 8) {
                Text("How focused were you?")
                    .font(.subheadline)

                Picker("Focus rating", selection: $focusRating) {
                    Text("1").tag(Int?.some(1))
                    Text("2").tag(Int?.some(2))
                    Text("3").tag(Int?.some(3))
                    Text("4").tag(Int?.some(4))
                    Text("5").tag(Int?.some(5))
                }
                .pickerStyle(.segmented)

                HStack {
                    Text("Low focus")
                    Spacer()
                    Text("High focus")
                }
                .font(.caption)
                .foregroundStyle(.secondary)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("What did you work on?")
                    .font(.subheadline)

                TextEditor(text: $completionComment)
                    .frame(minHeight: 90)
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color.secondary.opacity(0.25))
                    }
            }

            HStack {
                Spacer()
                Button("Save") {
                    guard let focusRating else { return }
                    viewModel.saveReviewForAwaitingRecord(
                        comment: completionComment,
                        focusRating: focusRating
                    )
                    completionComment = ""
                    self.focusRating = nil
                }
                .buttonStyle(.borderedProminent)
                .disabled(focusRating == nil)
                .keyboardShortcut(.defaultAction)
            }
        }
    }
}
