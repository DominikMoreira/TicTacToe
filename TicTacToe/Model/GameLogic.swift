//
//  GameLogic.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import Foundation

enum Player {
	case X
	case O
}

class ScoreModel: ObservableObject {
	@Published var xWins: Int = 0
	@Published var oWins: Int = 0
	
	func addScore(for player: Player) {
		switch player {
		case .X:
			xWins += 1
		case .O:
			oWins += 1
		}
	}
	
	func resetScores() {
		xWins = 0
		oWins = 0
	}
}

class TicTacModel: ObservableObject {
	
	@Published var board:[Player?] = Array(repeating: nil, count: 9) // nil is either X or O, whenever a user presses a button
	@Published var activePlayer:Player = .X // Durch @Published wird bei einer Wertänderung ein Ereignis ausgesendet, auf das SwiftUI reagieren kann und die View neu zeichnet.
	@Published var winner:Player? = nil
	@Published var hasWon:Bool = false
	@Published var isDrawFlag:Bool = false
	
	// Button pressed
	func buttonPressed(i: Int) {
		guard board[i] == nil && winner == nil else {
			// guard ist ein „umgekehrtes if“: Es kümmert sich zuerst um die Fehlerfälle, damit der Hauptfluss frei bleibt.
			return
		}
		
		board[i] = activePlayer // setzt X oder O in die Zelle
		
		if checkWinner() {
			winner = activePlayer
			hasWon = true
			print("Winner is: \(activePlayer)")
		} else if board.allSatisfy({ $0 != nil }) {
			// Kein Gewinner und Brett voll -> Unentschieden
			isDrawFlag = true
			print("CATS GAME")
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
		return ""
	}
	
	// Reset Game
	func resetGame() {
		board = Array(repeating: nil, count: 9)
		activePlayer = .X
		winner = nil
		hasWon = false
		isDrawFlag = false
	}
	
	// Check for Winner
	func checkWinner() -> Bool {
		
		let winTuples: [(Int, Int, Int)] = [(0,1,2), (3,4,5), (6,7,8), (0,3,6), (1,4,7), (2,5,8), (0,4,8), (2,4,6)]
		
		return winTuples.contains { (a, b, c) in
			board[a] == activePlayer && board[b] == activePlayer && board[c] == activePlayer
		}
	}
	
	func isDraw(board: [Player?]) -> Bool {
		let full = board.allSatisfy { $0 != nil }
		return full
	}
}
