//
//  ContentView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import SwiftUI
import ConfettiSwiftUI

enum InputMode {
	case tap
	case drag
}

struct ContentView: View {
	@State private var confettiCount: Int = 0
	@State private var inputMode: InputMode = .tap
	@State private var selectedGameMode: InputMode? = nil
	@State private var isShowingModeSelector: Bool = true

	// State objects
	@StateObject private var score: ScoreModel
	@StateObject private var ticTac: TicTacModel
	@StateObject private var timer: TimerModel

	init() {
		let scoreModel = ScoreModel()
		let tictacModel = TicTacModel(scoreModel: scoreModel)
		let timerModel = TimerModel()

		// connect to state objects
		_score = StateObject(wrappedValue: scoreModel)
		_ticTac = StateObject(wrappedValue: tictacModel)
		_timer = StateObject(wrappedValue: timerModel)

		// start timer via tictac
		tictacModel.onFirstMove = { [weak timerModel] in
			timerModel?.startTimer(active: .X)
		}
	}
	
    var body: some View {
		ZStack {
			if let gameMode = selectedGameMode {
				VStack(spacing: 16) {
					// Header-View
					HeaderView(xWins: score.xWins,
							   oWins: score.oWins,
							   activePlayer: ticTac.activePlayer,
							   inputMode: gameMode)

					// Timer
					TimerView(clock: timer)

					// Board-View
					BoardView(
						TicTac: ticTac,
						inputMode: gameMode,
						onTap: { i in ticTac.buttonPressed(i: i) }
					)
					.padding()

					if gameMode == .drag {
						VStack(spacing: 12) {
							// Submit Button
							Button("Submit Move") {
								ticTac.commitTempMoves()
							}
							.disabled(!ticTac.hasPendingMoves)
							.buttonStyle(.borderedProminent)
							.tint(.teal)
							.keyboardShortcut(.defaultAction)
						}
					}

					// Status-View (activePlayer - toggle)
					StatusView(activePlayer: ticTac.activePlayer)

					// Restart View
					ControlsView(
						onRestart: {
							ticTac.resetGame()
							score.resetScores()
							timer.reset()
							timer.startTimer(active: .X)

							selectedGameMode = nil
							isShowingModeSelector = true
						}
					)
				}
				.confettiCannon(trigger: $ticTac.confettiCount)
				.padding(8)
				.frame(minWidth: 480, idealWidth: 520, minHeight: 560)
				.background(Color.white)
			}
		}
		.sheet(isPresented: $isShowingModeSelector) {
			GameModeSelectionView(selectedMode: $selectedGameMode, isPresented: $isShowingModeSelector)
		}
		// Start clock with player x
		.onAppear {
			guard !timer.isRunning else { return }
			timer.startTimer(active: .X)
		}

		// Toggle clock
		.onChange(of: ticTac.activePlayer) {
			if timer.isRunning {
				timer.switchPlayer()
			}
		}
		.alert(item: $ticTac.activeAlert) { alertType in
			switch alertType {
			case .playerWon:
				return Alert(
					title: Text(alertType.title),
					primaryButton: .default(Text("New Game")) {
						ticTac.resetGame()
						timer.reset()
						timer.startTimer(active: .X)
					},
					secondaryButton: .default(Text("Replay")) {
						let events = ticTac.buildReplayEvents(from: ticTac.moveHistory)
						Task { await ticTac.replaySimple(events: events) }
					}
				)
			case .draw:
				return Alert(
					title: Text(alertType.title),
					primaryButton: .default(Text("New Game")) { /* ... */ },
					secondaryButton: .default(Text("Replay")) { /* ... */ }
				)
			case .timeout: // TODO: don´t work yet
				return Alert(
					title: Text(alertType.title),
					dismissButton: .default(Text("New Game")) { /* ... */ }
				)
			}
		}

		// alert: Timeout
		.alert("TIMEOUT", isPresented: $timer.isTimeout) {
			Button("New Game") {
				ticTac.resetGame()
				timer.reset()
				timer.startTimer(active: .X)
			}
		}
    }
}

#Preview {
    ContentView()
}
