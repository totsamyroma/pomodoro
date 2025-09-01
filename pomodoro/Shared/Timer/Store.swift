// Shared/TimerStore.swift
import Foundation
import Combine

@MainActor
public final class TimerStore: ObservableObject {
  @Published public private(set) var state = TimerState()
  @Published public private(set) var tick: Int = 0 // forces UI updates once per 100ms

  private var timer: DispatchSourceTimer?
  private let tickInterval: TimeInterval = 0.1

  public init() {}

  public func setDuration(_ seconds: TimeInterval) {
    guard state.status == .idle || state.status == .paused else { return }
    state.duration = max(1, seconds)
    if state.status == .finished { state.status = .idle }
  }

  public func start() {
    switch state.status {
    case .idle, .paused:
      state.startDate = Date()
      state.status = .running
      startTicker()
    case .running, .finished:
      break
    }
  }

  public func pause() {
    guard state.status == .running else { return }
    state.elapsedBeforePause = state.elapsed
    state.startDate = nil
    state.status = .paused
    stopTicker()
  }

  public func reset() {
    stopTicker()
    state = TimerState()
  }

  private func startTicker() {
    stopTicker()
    let t = DispatchSource.makeTimerSource(queue: .main)
    t.schedule(deadline: .now(), repeating: tickInterval)
    t.setEventHandler { [weak self] in
      guard let self else { return }
      self.tick &+= 1
      if self.state.remaining <= 0, self.state.status == .running {
        self.state.status = .finished
        self.stopTicker()
      }
    }
    t.resume()
    timer = t
  }

  private func stopTicker() {
    timer?.setEventHandler {}
    timer?.cancel()
    timer = nil
  }
}
