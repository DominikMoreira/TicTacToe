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

class TicTacModel: ObservableObject {
	
	@Published var board:[Player?] = Array(repeating: nil, count: 9) // nil is either X or O, whenever a user presses a button
	@Published var activePlayer:Player = .X
	@Published var winner:Player? = nil
	
	// Button pressed
	func buttonPressed(i: Int) {
		
		guard board[i] == nil && winner == nil else {
			return
		}
		
		board[i] = activePlayer
		
		if checkWinner() {
			winner = activePlayer
			print("Winner is: \(activePlayer)")
		} else {
			activePlayer = (activePlayer == .X) ? .O : .X
		}
	}
	
	// Label of Button
	func buttonLabel(i: Int) -> String {
		if let player = board[i] {
			return player == .X ? "X" : "O"
		}
		return ""
	}
	
	// Reset Game
	func resetGame() {
		board = Array(repeating: nil, count: 9)
		activePlayer = .X
		winner = nil
	}
	
	// Check for Winner
	func checkWinner() -> Bool {
		
		// Rows
		for i in stride(from: 0, to: 9, by: 3) {
			if board[i] == activePlayer && board[i+1] == activePlayer && board[i+2] == activePlayer {
				return true
			}
		}
		
		// Columns
		for i in 0..<3 {
			if board[i] == activePlayer && board[i+3] == activePlayer && board[i+6] == activePlayer {
				return true
			}
		}
		
		// Diagonals
		if board[0] == activePlayer && board[4] == activePlayer && board[8] == activePlayer {
			return true
		}
		
		if board[2] == activePlayer && board[4] == activePlayer && board[6] == activePlayer {
			return true
		}
		
		
		return false
	}
}
