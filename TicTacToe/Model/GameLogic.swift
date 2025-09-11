//
//  GameLogic.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import Foundation
import SwiftUI

enum Player {
	case X
	case O
}

class TicTacModel: ObservableObject {
	
	@Published var board:[Player?] = Array(repeating: nil, count: 9) // nil is either X or O, whenever a user presses a button
	@Published var activePlayer:Player = .X // Durch @Published wird bei einer Wertänderung ein Ereignis ausgesendet, auf das SwiftUI reagieren kann und die View neu zeichnet.
	@Published var winner:Player? = nil
	@Published var hasWon:Bool = false
	@Published var isDrawFlag:Bool = false
	@Published var confettiCount : Int = 0
	
	var didCelebrate = false
	var onFirstMove: (() -> Void)?
	private var hasStarted: Bool = false
	var pendingMoveIndex: Int? = nil // store the index of the cell where the piece was dropped but not yet confirmed.
	
	// Button pressed
	func buttonPressed(i: Int) {
		guard board[i] == nil && winner == nil else {
			// guard ist ein „umgekehrtes if“: Es kümmert sich zuerst um die Fehlerfälle, damit der Hauptfluss frei bleibt.
			return
		}
		if !hasStarted {
			hasStarted = true
			onFirstMove?()
		}
		
		board[i] = activePlayer // setzt X oder O in die Zelle
		
		if checkWinner() {
			winner = activePlayer
			hasWon = true
			print("Winner is: \(activePlayer)")
			didCelebrate = false
		} else if board.allSatisfy({ $0 != nil }) {
			// Kein Gewinner und Brett voll -> Unentschieden
			isDrawFlag = true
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
		if let player = board[i] {
			return player == .X ? "X" : "O" // kürzere Schreibweise -> Ternärer Operator: if player x -> x sonst o
		}
		
		if let pending = pendingMoveIndex, pending == i {
			return activePlayer == .X ? "X" : "O"
		}
		return ""
	}
	
	// Reset Game
	func resetGame() {
		board = Array(repeating: nil, count: 9)
		activePlayer = .X
		winner = nil
		hasWon = false
		isDrawFlag = false
		hasStarted = false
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
		}
		return won
	}
	
	func isDraw(board: [Player?]) -> Bool {
		let full = board.allSatisfy { $0 != nil }
		return full
	}
	
	func colorForCell(i: Int) -> Color {
		if let pending = pendingMoveIndex, pending == i {
			return activePlayer == .X ? .blue : .red
		}
		if let player = board[i] {
			return player == .X ? .blue : .red
		}
		return .gray
	}
}
