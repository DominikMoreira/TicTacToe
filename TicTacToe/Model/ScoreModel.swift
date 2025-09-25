//
//  ScoreModel.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 03.09.25.
//

import Foundation

// AppKit
import Combine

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
