//
//  GameLogic.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import Foundation
import SwiftUI

// AppKit
import Combine

@MainActor
class TicTacModel: ObservableObject {
	// Models
	private let scoreModel: ScoreModel
	let timerModel: TimerModel

	// Subscriptions
	private var cancellables = Set<AnyCancellable>()

	// UI/session state moved from ContentView
	@Published var selectedGameMode: InputMode? = nil
	@Published var isShowingModeSelector: Bool = true

	@Published var board:[Player?] = Array(repeating: nil, count: 9) // nil is either X or O, whenever a user presses a button
	@Published var activePlayer:Player = .X // Durch @Published wird bei einer Wertänderung ein Ereignis ausgesendet, auf das SwiftUI reagieren kann und die View neu zeichnet.
	@Published var winner:Player? = nil
	@Published var hasWon:Bool = false
	@Published var isDrawFlag:Bool = false
	@Published var confettiCount : Int = 0
	@Published var tempBoard: [Player?] = Array(repeating: nil, count: 9)
	@Published var hasPendingMoves: Bool = false
	@Published var moveHistory: [(index: Int, player: Player)] = []
	@Published var activeAlert: GameAlert? = nil // new alert refactor

	var didCelebrate = false
	var onFirstMove: (() -> Void)?
	private var hasStarted: Bool = false

	init(scoreModel: ScoreModel, timerModel: TimerModel) {
		self.scoreModel = scoreModel
		self.timerModel = timerModel

		// Observe timer timeout and surface as game alert
		self.timerModel.$isTimeout
			.removeDuplicates()
			.filter { $0 }
			.sink { [weak self] _ in
				guard let self else { return }
				self.activeAlert = .timeout
			}
			.store(in: &cancellables)
	}

	// Button pressed
	func buttonPressed(i: Int) {
		// Block input on timeout or finished game
		guard timerModel.isTimeout == false else {
			activeAlert = .timeout
			return
		}
		guard board[i] == nil && winner == nil else {
			// guard ist ein „umgekehrtes if“: Es kümmert sich zuerst um die Fehlerfälle, damit der Hauptfluss frei bleibt.
			return
		}
		if !hasStarted {
			hasStarted = true
			onFirstMove?()
		}

		board[i] = activePlayer // setzt X oder O in die Zelle

		// replay
		moveHistory.append( (index: i, player: activePlayer) )

		if checkWinner() {
			winner = activePlayer
			activeAlert = .playerWon(player: activePlayer)
			hasWon = true
			print("Winner is: \(activePlayer)")
			didCelebrate = false
		} else if board.allSatisfy({ $0 != nil }) {
			// Kein Gewinner und Brett voll -> Unentschieden
			isDrawFlag = true
			activeAlert = .draw
			print("DRAW")
		} else {
			if activePlayer == .X {
				activePlayer = .O
			} else {
				activePlayer = .X
			}
		}
	}

	// Label of Button
	func buttonLabel(i: Int) -> String {
		// 1. - checking the real board
		if let player = board[i] {
			return player == .X ? "X" : "O"
		}

		// 2. - checking the temp board
		if let tempPlayer = tempBoard[i] {
			return tempPlayer == .X ? "X" : "O"
		}

		return ""
	}

	// Reset Game
	func resetGame() {
		board = Array(repeating: nil, count: 9)
		tempBoard = Array(repeating: nil, count: 9)
		activePlayer = .X
		winner = nil
		hasWon = false
		isDrawFlag = false
		hasStarted = false
		hasPendingMoves = false
		moveHistory.removeAll()
		timerModel.isTimeout = false
		activeAlert = nil
	}

	// Check for Winner
	func checkWinner() -> Bool {

		let winTuples: [(Int, Int, Int)] = [(0,1,2), (3,4,5), (6,7,8), (0,3,6), (1,4,7), (2,5,8), (0,4,8), (2,4,6)]

		let won =  winTuples.contains { (a, b, c) in
			board[a] == activePlayer && board[b] == activePlayer && board[c] == activePlayer
		}

		// Confetti-Cannon
		if won && !didCelebrate {
			didCelebrate = true
			confettiCount += 1
			scoreModel.addScore(for: self.activePlayer)
		}
		return won
	}

	func isDraw(board: [Player?]) -> Bool {
		let full = board.allSatisfy { $0 != nil }
		return full
	}

	func colorForCell(i: Int) -> Color {
		if let player = board[i] {
			return player == .X ? .blue : .red
		}

		if let tempPlayer = tempBoard[i] {
			let baseColor = tempPlayer == .X ? Color.blue : Color.red
			return baseColor.opacity(0.6) // Transparancy 60% for temp moves
		}
		return .gray
	}

	func addTempMove(at index: Int) {
		print("DEBUG XXX tempMove to index \(index)")
		guard timerModel.isTimeout == false else {
			activeAlert = .timeout
			return
		}
		guard tempBoard[index] == nil && board[index] == nil else { return }

		tempBoard[index] = activePlayer
		hasPendingMoves = true
		moveHistory.append((index: index, player: activePlayer))
	}

	func removeTempMove(at index: Int) {
		guard timerModel.isTimeout == false else {
			activeAlert = .timeout
			return
		}
		guard tempBoard[index] != nil && board[index] == nil else { return }

		tempBoard[index] = nil
		moveHistory.removeAll { $0.index == index }
		hasPendingMoves = !moveHistory.isEmpty
	}

	func clearTempMoves() {
		tempBoard = board
		hasPendingMoves = false
	}

	func commitTempMoves() {
		guard timerModel.isTimeout == false else {
			activeAlert = .timeout
			return
		}
		guard hasPendingMoves else { return }

		if let lastMove = moveHistory.last {
			buttonPressed(i: lastMove.index)
		}
		clearTempMoves()
	}

	// build events from history
	func buildReplayEvents(from moveHistory: [(index: Int, player: Player)]) -> [ReplayEvent] {
		var events: [ReplayEvent] = []
		var i = 0

		while i < moveHistory.count {
			let cur = moveHistory[i]

			// is there a next entry?
			if i + 1 < moveHistory.count {
				let next = moveHistory[i+1]

				if cur.player == next.player {
					// same person = tempMove
					if cur.index != next.index {
						events.append(.tempPlace(index: cur.index, player: cur.player))
						events.append(.remove(index: cur.index))
					}
					events.append(.place(index: next.index, player: next.player))
					i += 2
					continue
				}
			}
			// regular move: player toggled
			events.append(.place(index: cur.index, player: cur.player))
			i += 1
		}
		return events
	}

	func replaySimple(events: [ReplayEvent]) async {
		// clean state
		board = Array(repeating: nil, count: 9)
		tempBoard = Array(repeating: nil, count: 9)

		for ev in events {
			// pause between steps
			try? await Task.sleep(for: .seconds(0.5))

			withAnimation(.easeInOut(duration: 0.25)) {
				switch ev {
				case .tempPlace(let idx, let player):
					tempBoard[idx] = player
				case .remove(let idx):
					tempBoard[idx] = nil
				case .place(let idx, let player):
					tempBoard[idx] = nil
					board[idx] = player
				}
			}
		}
	}

	func handleDrop(of move: GamePiece, at destinationIndex: Int) {
		print("DEBUG: Gamepiece = \(move), destinationIndex = \(destinationIndex)")
		print("XXX DEBUG: handledrop")
		guard timerModel.isTimeout == false else {
			activeAlert = .timeout
			return
		}
		guard board[destinationIndex] == nil, tempBoard[destinationIndex] == nil else {
			return
		}

		// build movehistory
		let cellHasTempPiece = (tempBoard[destinationIndex] != nil)
		if cellHasTempPiece {
			removeTempMove(at: destinationIndex)
		} else {
			addTempMove(at: destinationIndex)
		}

		if let sourceIndex = move.sourceIndex {
			guard tempBoard[sourceIndex] == move.player else { return }
			tempBoard[sourceIndex] = nil
			tempBoard[destinationIndex] = move.player
		}
		else {
			guard move.player == self.activePlayer else { return }
			tempBoard[destinationIndex] = move.player
			hasPendingMoves = true
		}
	}

	// Delete after moveHistory has been implemented in Appkit-Drop Mode
	func prepareTempDrop(of move: GamePiece, at destinationIndex: Int) -> Bool {
		guard board[destinationIndex] == nil,
			  tempBoard[destinationIndex] == nil,
			  move.player == self.activePlayer else {
			return false // Gib ein 'false' zurück, wenn der Zug ungültig ist
		}
		addTempMove(at: destinationIndex)

		return true
	}
}
