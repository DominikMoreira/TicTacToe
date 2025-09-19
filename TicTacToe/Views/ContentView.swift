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

	@ObservedObject var TicTac = TicTacModel()
	@ObservedObject var Score = ScoreModel()
	@ObservedObject var Timer = TimerModel()
	init() {
		TicTac.onFirstMove = { [weak Timer] in
			Timer?.startTimer(active: .X) // explizit bei X starten
		}
	}
	
    var body: some View {
		ZStack {
			if let gameMode = selectedGameMode {
				VStack(spacing: 16) {
					// Header-View
					HeaderView(xWins: Score.xWins,
							   oWins: Score.oWins,
							   activePlayer: TicTac.activePlayer,
							   inputMode: gameMode)

					// Timer
					TimerView(clock: Timer)

					// Board-View
					BoardView(
						TicTac: TicTac,
						inputMode: gameMode,
						onTap: { i in TicTac.buttonPressed(i: i) }
					)
					.padding()

					if gameMode == .drag {
						VStack(spacing: 12) {
							// Submit Button
							Button("Submit Move") {
								TicTac.commitTempMoves()
							}
							.disabled(!TicTac.hasPendingMoves)
							.buttonStyle(.borderedProminent)
							.tint(.teal)
							.keyboardShortcut(.defaultAction)
						}
					}

					// Status-View (activePlayer - toggle)
					StatusView(activePlayer: TicTac.activePlayer)

					// Restart View
					ControlsView(
						onRestart: {
							TicTac.resetGame()
							Score.resetScores()
							Timer.reset()
							Timer.startTimer(active: .X)

							selectedGameMode = nil
							isShowingModeSelector = true
						}
					)
				}
				.confettiCannon(trigger: $TicTac.confettiCount)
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
			guard !Timer.isRunning else { return }
			Timer.startTimer(active: .X)
		}

		// Toggle clock
		.onChange(of: TicTac.activePlayer) {
			if Timer.isRunning {
				Timer.switchPlayer()
			}
		}

		// Alert: Spieler hat gewonnen
		.alert("Player \(TicTac.activePlayer) won!", isPresented: $TicTac.hasWon) {
			Button("New Game") {
				Score.addScore(for: TicTac.activePlayer)
				TicTac.resetGame()
				Timer.reset()
				Timer.startTimer(active: .X)
			}
			Button("Replay") {
				Score.addScore(for: TicTac.activePlayer)
				let events = TicTac.buildReplayEvents(from: TicTac.moveHistory)
				Task { await TicTac.replaySimple(events: events) }
			}
		}
		// Alert: Draw
		.alert("Draw", isPresented: $TicTac.isDrawFlag) {
			Button("New Game") {
				TicTac.resetGame()
				Timer.reset()
				Timer.startTimer(active: .X)
			}
			Button("Replay") {
				Score.addScore(for: TicTac.activePlayer)
				let events = TicTac.buildReplayEvents(from: TicTac.moveHistory)
				Task { await TicTac.replaySimple(events: events) }
			}
		}

		// alert: Timeout
		.alert("TIMEOUT", isPresented: $Timer.isTimeout) {
			Button("New Game") {
				TicTac.resetGame()
				Timer.reset()
				Timer.startTimer(active: .X)
			}
		}
    }
}

#Preview {
    ContentView()
}
