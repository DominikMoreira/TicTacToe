//
//  ContentView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import SwiftUI
import ConfettiSwiftUI

struct ContentView: View {
	@EnvironmentObject var viewModel: TicTacViewModel

	@State private var selectedGameMode: ObjCInputMode? = nil
	@State private var isShowingModeSelector: Bool = true

	private var gameLogic: TicTacModel { viewModel.gameLogic }
	private var score: ScoreModelObjC { gameLogic.scoreModel }
	private var timerAdapter: TimerModelSwiftAdapter { viewModel.timerAdapter }
	
	var body: some View {
		ZStack {
			if let gameMode = selectedGameMode {
				VStack(spacing: 16) {
					// Header-View
					HeaderView(xWins: score.xWins,
							   oWins: score.oWins,
							   activePlayer: gameLogic.activePlayer,
							   inputMode: gameMode)

					// Timer
					TimerView(clock: timerAdapter)

					// Board-View
					BoardView(
						inputMode: gameMode,
						onTap: { i in gameLogic.buttonPressed(at: i) }
					)
					.padding()

					if gameMode == .drag {
						VStack(spacing: 12) {
							// Submit Button
							Button("Submit Move") {
								gameLogic.commitTempMoves()
							}
							.disabled(!gameLogic.hasPendingMoves)
							.buttonStyle(.borderedProminent)
							.tint(.teal)
							.keyboardShortcut(.defaultAction)
						}
					}

					// Status-View (activePlayer - toggle)
					StatusView(activePlayer: gameLogic.activePlayer)

					// Restart View
					ControlsView(
						onRestart: {
							gameLogic.resetGame()
							score.resetScores()
							timerAdapter.reset()
							timerAdapter.startTimer(for: .X)

							self.selectedGameMode = nil
							self.isShowingModeSelector = true
						}
					)
				}
//				.confettiCannon(trigger: Binding(
//					get: { Int(gameLogic.confettiCount) },
//					set: { _ in }
//				))
				.padding(8)
				.frame(minWidth: 480, idealWidth: 520, minHeight: 560)
				.background(Color.white)
			}
		}
		.sheet(isPresented: $isShowingModeSelector) {
			GameModeSelectionView(onSelect: { selectedMode in
				self.selectedGameMode = selectedMode
				self.isShowingModeSelector = false
				viewModel.gameLogic.gameMode = selectedMode
			})
		}
		// Start clock with player x
		.onAppear {
			guard !timerAdapter.isRunning else { return }
			timerAdapter.startTimer(for: .X)
		}

		.alert(item: Binding(
			get: { viewModel.gameLogic.activeAlert },
			set: { _ in viewModel.gameLogic.activeAlert = nil }
		)) { alert in
			switch alert.type {
			case .playerWon:
				return Alert(
					title: Text(alert.title),
					primaryButton: .default(Text("New Game")) {
						print("DEBUG [Alert.playerWon] New Game tapped — resetting game and timer")
						gameLogic.resetGame()
						print("DEBUG [Alert.playerWon] Game reset completed")
						timerAdapter.reset()
						print("DEBUG [Alert.playerWon] Timer reset completed")
						timerAdapter.startTimer(for: .X)
						print("DEBUG [Alert.playerWon] Timer started for player X")
					},
					secondaryButton: .default(Text("Replay")) {
						let events = gameLogic.buildReplayEvents(gameLogic.moveHistory)
						print("DEBUG [Alert.playerWon] Replay tapped — events count: \(events.count)")
						Task {
							await gameLogic.replaySimple(events)
							print("DEBUG [Alert.playerWon] Replay finished")
						}
					}
				)
			case .draw:
				return Alert(
					title: Text(alert.title),
					primaryButton: .default(Text("New Game")) {
						print("DEBUG [Alert.draw] New Game tapped — resetting game and timer")
						gameLogic.resetGame()
						print("DEBUG [Alert.draw] Game reset completed")
						timerAdapter.reset()
						print("DEBUG [Alert.draw] Timer reset completed")
						timerAdapter.startTimer(for: .X)
						print("DEBUG [Alert.draw] Timer started for player X")
					},
					secondaryButton: .default(Text("Replay")) {
						let events = gameLogic.buildReplayEvents(gameLogic.moveHistory)
						print("DEBUG [Alert.draw] Replay tapped — events count: \(events.count)")
						Task {
							await gameLogic.replaySimple(events)
							print("DEBUG [Alert.draw] Replay finished")
						}
					}
				)
			case .timeout:
				return Alert(
					title: Text(alert.title),
					dismissButton: .default(Text("New Game")) {
						print("DEBUG [Alert.timeout] New Game tapped — resetting game and timer")
						gameLogic.resetGame()
						print("DEBUG [Alert.timeout] Game reset completed")
						timerAdapter.reset()
						print("DEBUG [Alert.timeout] Timer reset completed")
						timerAdapter.startTimer(for: .X)
						print("DEBUG [Alert.timeout] Timer started for player X")
					}
				)
			}
		}
    }
}

// Sage dem Swift-Compiler, dass er die KVO-Benachrichtigungen von ScoreModelObjC
// als "beobachtbar" im Sinne von Combine/SwiftUI interpretieren soll.
extension GameAlert: Identifiable {
	public var id: String {
		return self.identifier
	}
}
