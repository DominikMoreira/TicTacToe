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

enum ReplayEvent {
	case tempPlace(index: Int, player: PlayerObject)
	case remove(index: Int)
	case place(index: Int, player: PlayerObject)
}

nonisolated struct GamePiece: Codable {
	var player: PlayerObject
	var sourceIndex: Int?

	// Explicit initializer to replace the lost memberwise initializer
	init(player: PlayerObject, sourceIndex: Int?) {
		self.player = player
		self.sourceIndex = sourceIndex
	}

	// 1. Definiere die Schlüssel, die in den kodierten Daten erwartet werden.
	// Das sind die "Namen" der Eigenschaften in der JSON-Datei.
	enum CodingKeys: String, CodingKey {
		case player
		case sourceIndex
	}

	// 2. Implementiere den Decodable-Initialisierer manuell
	init(from decoder: Decoder) throws {
		// Erstelle einen Container, der die Daten enthält,
		// indiziert durch unsere CodingKeys.
		let container = try decoder.container(keyedBy: CodingKeys.self)

		// Dekodiere 'sourceIndex' wie gewohnt (falls vorhanden).
		self.sourceIndex = try container.decodeIfPresent(Int.self, forKey: .sourceIndex)

		// *** Der entscheidende Teil ***
		// Lies den rohen Int-Wert für 'player'.
		let playerRawValue = try container.decode(Int.self, forKey: .player)

		// Versuche, aus dem rohen Int-Wert ein PlayerObject-Enum zu erstellen.
		// Wenn das fehlschlägt (z.B. weil eine ungültige Zahl wie '3' in den Daten steht),
		// lösen wir einen Fehler aus.
		guard let player = PlayerObject(rawValue: playerRawValue) else {
			throw DecodingError.dataCorruptedError(forKey: .player, in: container, debugDescription: "Ungültiger PlayerObject-Wert gefunden: \(playerRawValue)")
		}

		// Weise das erfolgreich erstellte Enum zu.
		self.player = player
	}

	// Ergänze Encodable, da PlayerObject (ObjC-Enum) nicht automatisch Encodable ist.
	func encode(to encoder: Encoder) throws {
		var container = encoder.container(keyedBy: CodingKeys.self)
		try container.encode(player.rawValue, forKey: .player)
		try container.encodeIfPresent(sourceIndex, forKey: .sourceIndex)
	}
}


#if canImport(SwiftUI)
import SwiftUI

nonisolated extension GamePiece: Transferable {
	static var transferRepresentation: some TransferRepresentation {
		CodableRepresentation(contentType: .data)
	}
}
#endif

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

