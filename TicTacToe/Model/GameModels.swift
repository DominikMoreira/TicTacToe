//
//  GameModels.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 23.09.25.
//

import Foundation
import UniformTypeIdentifiers

// AppKit
import Combine

// new alerts
enum GameAlert: Identifiable {
	case playerWon(player: PlayerObject)
	case draw
	case timeout

	var id: String {
		switch self {
		case .playerWon: return "playerWon"
		case .draw: return "draw"
		case .timeout: return "timeout"
		}
	}

	// add title attributes
	var title: String {
		switch self {
		case .playerWon(let player):
			return "Spieler \(player.rawValue) hat gewonnen!"
		case .draw:
			return "Unentschieden"
		case .timeout:
			return "ZEIT ABGELAUFEN"
		}
	}
}

