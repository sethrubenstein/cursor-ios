import SwiftUI

/// Coordinates the automatic rotation between screensaver phases.
/// Phases: Weekly Forecast → Daily Detail → YouTube → repeat
struct ScreensaverView: View {
    @Environment(AppState.self) private var appState
    var onDismiss: () -> Void

    @State private var currentPhase: ScreensaverPhase = .weeklyForecast
    @State private var phaseTimer: Timer?
    @State private var remainingTime: TimeInterval = 0
    @State private var appeared = false

    private var current: CurrentWeatherData {
        appState.weatherService.current ?? .placeholder
    }

    private var daily: [DayForecast] {
        appState.weatherService.daily.isEmpty ? DayForecast.placeholders : appState.weatherService.daily
    }

    private var hourly: [HourForecast] {
        appState.weatherService.hourlyToday
    }

    var body: some View {
        ZStack {
            // MARK: - Phase Content
            Group {
                switch currentPhase {
                case .weeklyForecast:
                    WeeklyForecastView(
                        current: current,
                        daily: daily,
                        unit: appState.temperatureUnit
                    )
                    .transition(.opacity)

                case .dailyDetail:
                    DailyDetailView(
                        current: current,
                        hourly: hourly,
                        today: daily.first,
                        unit: appState.temperatureUnit
                    )
                    .transition(.opacity)

                case .youtube:
                    YouTubeFeedView()
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 1.2), value: currentPhase)

            // MARK: - Phase Indicator Dots
            VStack {
                Spacer()
                HStack(spacing: 8) {
                    ForEach(ScreensaverPhase.allCases, id: \.self) { phase in
                        Circle()
                            .fill(phase == currentPhase ? Color.white : Color.white.opacity(0.3))
                            .frame(width: phase == currentPhase ? 10 : 7, height: phase == currentPhase ? 10 : 7)
                            .animation(.easeInOut(duration: 0.3), value: currentPhase)
                    }
                }
                .padding(.bottom, 20)
            }
        }
        // MARK: - tvOS Focus / Remote Events
        .onPlayPauseCommand { dismissScreensaver() }
        .onMoveCommand { _ in dismissScreensaver() }
        .onExitCommand { dismissScreensaver() }
        .onTapGesture { dismissScreensaver() }
        .onAppear {
            startScreensaver()
        }
        .onDisappear {
            stopScreensaver()
        }
    }

    // MARK: - Screensaver Control

    private func startScreensaver() {
        currentPhase = .weeklyForecast
        appState.musicService.play()
        scheduleNextPhase()
    }

    private func stopScreensaver() {
        phaseTimer?.invalidate()
        phaseTimer = nil
        appState.musicService.fadeVolume(to: 0, duration: 1.0)
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
            appState.musicService.pause()
        }
    }

    private func dismissScreensaver() {
        stopScreensaver()
        withAnimation(.easeInOut(duration: 0.4)) {
            onDismiss()
        }
    }

    private func scheduleNextPhase() {
        phaseTimer?.invalidate()
        let duration = currentPhase.duration

        // Manage music volume for YouTube phase
        if currentPhase == .youtube {
            appState.musicService.fadeVolume(to: 0.15, duration: 1.5)
        } else {
            appState.musicService.fadeVolume(to: 0.65, duration: 1.5)
        }

        phaseTimer = Timer.scheduledTimer(withTimeInterval: duration, repeats: false) { _ in
            advancePhase()
        }
    }

    private func advancePhase() {
        withAnimation(.easeInOut(duration: 1.2)) {
            currentPhase = currentPhase.next
        }
        scheduleNextPhase()
    }
}
