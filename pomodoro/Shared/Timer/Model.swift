// Shared/TimerModels.swift
import Foundation
import Combine

public enum TimerStatus: String, Codable {
  case idle, running, paused, finished
}

public struct TimerState: Codable, Equatable {
  public var duration: TimeInterval = 60      // total seconds
  public var startDate: Date? = nil
  public var elapsedBeforePause: TimeInterval = 0
  public var status: TimerStatus = .idle

  public init() {}

  public var elapsed: TimeInterval {
    switch status {
    case .running:
      guard let start = startDate else { return elapsedBeforePause }
      return elapsedBeforePause + Date().timeIntervalSince(start)
    case .paused, .idle, .finished:
      return elapsedBeforePause
    }
  }

  public var remaining: TimeInterval {
    max(0, duration - elapsed)
  }
}
