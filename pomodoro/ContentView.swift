// iOS+macOS/ContentView.swift
import SwiftUI

struct ContentView: View {
  @EnvironmentObject var store: TimerStore     // ← was @StateObject
  @State private var minutes: Int = 1

  var body: some View {
    VStack(spacing: 16) {
      Text(timeString(store.state.remaining))
        .font(.system(size: 56, weight: .bold, design: .rounded))
        .monospacedDigit()

      HStack {
        Stepper("Minutes: \(minutes)", value: $minutes, in: 1...180, onEditingChanged: { _ in
          store.setDuration(TimeInterval(minutes * 60))
        })
        .disabled(store.state.status == .running)
      }

      HStack(spacing: 12) {
        Button(action: store.start) { Label(store.state.status == .paused ? "Resume" : "Start", systemImage: "play.fill") }
          .buttonStyle(.borderedProminent)
          .disabled(store.state.status == .running || (store.state.status == .finished && store.state.remaining <= 0))

        Button(action: store.pause) { Label("Pause", systemImage: "pause.fill") }
          .buttonStyle(.bordered)
          .disabled(store.state.status != .running)

        Button(role: .destructive, action: store.reset) { Label("Reset", systemImage: "stop.fill") }
          .buttonStyle(.bordered)
      }
    }
    .padding(24)
    .onAppear {
      if store.state.duration == 60 { // first run default
        store.setDuration(TimeInterval(minutes * 60))
      }
    }
  }

  private func timeString(_ seconds: TimeInterval) -> String {
    let s = max(0, Int(seconds.rounded(.down)))
    return String(format: "%02d:%02d", s/60, s%60)
  }
}
