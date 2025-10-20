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

enum Player: String, Codable {
	case X
	case O
}

// Translates Player from Swift to ObjC and vice versa
@objc public enum PlayerObject: Int, Codable {
	case X
	case O
}

enum ReplayEvent {
	case tempPlace(index: Int, player: Player)
	case remove(index: Int)
	case place(index: Int, player: Player)
}

nonisolated struct GamePiece: Codable {
	var player: Player
	var sourceIndex: Int?
}

#if canImport(SwiftUI)
import SwiftUI

nonisolated extension GamePiece: Transferable {
	static var transferRepresentation: some TransferRepresentation {
		CodableRepresentation(contentType: .data)
	}
}
#endif

enum InputMode {
	case tap
	case drag
}

// new alerts
enum GameAlert: Identifiable {
	case playerWon(player: Player)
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

// Sage dem Swift-Compiler, dass er die KVO-Benachrichtigungen von ScoreModelObjC
// als "beobachtbar" im Sinne von Combine/SwiftUI interpretieren soll.
extension ScoreModelObjC: ObservableObject {}

