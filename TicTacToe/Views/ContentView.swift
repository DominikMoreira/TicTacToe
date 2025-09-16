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

	@ObservedObject var TicTac = TicTacModel()
	@ObservedObject var Score = ScoreModel()
	@ObservedObject var Timer = TimerModel()
	
	init() {
		TicTac.onFirstMove = { [weak Timer] in
			Timer?.startTimer(active: .X) // explizit bei X starten
		}
	}
	
    var body: some View {
		VStack(spacing: 16) {
			// Header-View
			HeaderView(xWins: Score.xWins,
					   oWins: Score.oWins,
					   activePlayer: TicTac.activePlayer)

			// Timer
			TimerView(clock: Timer)

			Picker("Modus", selection: $inputMode) {
				Text("Klick").tag(InputMode.tap);
				Text("Drag").tag(InputMode.drag)
					.pickerStyle(.segmented);
			}

			// Board-View
			BoardView(
				TicTac: TicTac,
				inputMode: inputMode,
				onTap: { i in TicTac.buttonPressed(i: i) }
			)
			.padding()

			if inputMode == .drag {
				VStack(spacing: 12) {
					// Submit Button
					Button("Submit Move") {
						TicTac.commitTempMoves()
					}
					.disabled(!TicTac.hasPendingMoves)
					.buttonStyle(.borderedProminent)
					.tint(.green)

					// Clear Button
					Button("Clear Moves") {
						TicTac.clearTempMoves()
					}
					.disabled(!TicTac.hasPendingMoves)
					.buttonStyle(.borderedProminent)
					.tint(.orange)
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
				}
			)
        }
		.confettiCannon(trigger: $TicTac.confettiCount)
		.padding(8)
		.frame(minWidth: 480, idealWidth: 520, minHeight: 560)
		.background(Color.white)
		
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
		.alert("Spieler \(TicTac.activePlayer) hat gewonnen!", isPresented: $TicTac.hasWon) {
			Button("Neustart") {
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
		.alert("Unentschieden", isPresented: $TicTac.isDrawFlag) {
			Button("Neustart") {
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
			Button("Neustart") {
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
