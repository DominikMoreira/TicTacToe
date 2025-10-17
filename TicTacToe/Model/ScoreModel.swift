//
//  ScoreModel.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 03.09.25.
//

import Foundation

// AppKit
import Combine

// Only data protocol
@objc public protocol ScoreDataProtocol {
	// Properties
	var xWins: Int { get }
	var oWins: Int { get }

	// Methods
	func addScore(for: PlayerObject)
	func resetScores()
}

public protocol ScoreProviding: ScoreDataProtocol, ObservableObject {
	// no new requirements, this protocol combines dataProtocol with ObservableObject (only avail. in Swift)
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

// extension to make ScoreModel class conform to protocol
extension ScoreModel: ScoreProviding {
	// xWins & oWins are already conform to protocol - nothing to change for them

	public func addScore(for player: PlayerObject) {
		// convert von objc-type to swift-type
		let swiftPlayer: Player = (player == .X) ? .X : .O

		// call original method
		self.addScore(for: swiftPlayer)
	}
	// ResetScore needs no changes
}
