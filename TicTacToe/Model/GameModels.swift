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
