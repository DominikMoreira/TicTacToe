//
//  ContentView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import SwiftUI
import ConfettiSwiftUI

struct ContentView: View {
	@State private var confettiCount: Int = 0

	// State objects
	@StateObject private var score: ScoreModelObjC
	@StateObject private var ticTac: SwiftTicTacModel_Legacy
	@StateObject private var timer: TimerModelSwiftAdapter

	init(scoreProvider: ScoreModelObjC, tictacModel: SwiftTicTacModel_Legacy, timerModel: TimerModelSwiftAdapter) {
		// connect to state objects
		_score = StateObject(wrappedValue: scoreProvider)
		_ticTac = StateObject(wrappedValue: tictacModel)
		_timer = StateObject(wrappedValue: timerModel)

		// start timer via tictac
		tictacModel.onFirstMove = { [weak timerModel] in
			timerModel?.startTimer(for: .X)
		}
	}
	
    var body: some View {
		ZStack {
			if let gameMode = ticTac.selectedGameMode {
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
							timer.startTimer(for: .X)

							ticTac.selectedGameMode = nil
							ticTac.isShowingModeSelector = true
						}
					)
				}
				.confettiCannon(trigger: $ticTac.confettiCount)
				.padding(8)
				.frame(minWidth: 480, idealWidth: 520, minHeight: 560)
				.background(Color.white)
			}
		}
		.sheet(isPresented: $ticTac.isShowingModeSelector) {
			GameModeSelectionView(
				selectedMode: $ticTac.selectedGameMode,
				isPresented: $ticTac.isShowingModeSelector
			)
		}
		// Start clock with player x
		.onAppear {
			guard !timer.isRunning else { return }
			timer.startTimer(for: .X)
		}

		// Toggle clock
		.onChange(of: ticTac.activePlayer) {
			if timer.isRunning {
				timer.switchPlayer()
			}
		}
		.alert(item: $ticTac.activeAlert) { alert in
			switch alert.type {
			case .playerWon:
				return Alert(
					title: Text(alert.title),
					primaryButton: .default(Text("New Game")) {
						ticTac.resetGame()
						timer.reset()
						timer.startTimer(for: .X)
					},
					secondaryButton: .default(Text("Replay")) {
						let events = ticTac.buildReplayEvents(from: ticTac.moveHistory)
						Task { await ticTac.replaySimple(events: events) }
					}
				)
			case .draw:
				return Alert(
					title: Text(alert.title),
					primaryButton: .default(Text("New Game")) { /* ... */ },
					secondaryButton: .default(Text("Replay")) { /* ... */ }
				)
			case .timeout: // TODO: don´t work yet
				return Alert(
					title: Text(alert.title),
					dismissButton: .default(Text("New Game")) {
						ticTac.resetGame()
						timer.reset()
						timer.startTimer(for: .X)
					}
				)
			}
		}
    }
}

// Sage dem Swift-Compiler, dass er die KVO-Benachrichtigungen von ScoreModelObjC
// als "beobachtbar" im Sinne von Combine/SwiftUI interpretieren soll.
extension ScoreModelObjC: ObservableObject {}
extension GameAlert: Identifiable {
	public var id: String {
		return self.identifier
	}
}
extension TicTacModel: ObservableObject {}
