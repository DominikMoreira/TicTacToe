//
//  DraggableView.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 06.10.25.
//

import Cocoa

private let gamePieceDragDataType = NSPasteboard.PasteboardType("com.dominikwunderlich.tictactoe.gamepiece")

class DraggableView: NSView, NSDraggingSource {
	@IBInspectable var playerString: String = ""

	private var player: PlayerObject? {
		// Try numeric mapping first (e.g., "0" -> .X, "1" -> .O)
		if let intValue = Int(playerString) {
			return PlayerObject(rawValue: intValue)
		}
		// Fallback to symbolic mapping (e.g., "X" or "O")
		switch playerString.trimmingCharacters(in: .whitespacesAndNewlines).uppercased() {
		case "X":
			return .X
		case "O":
			return .O
		default:
			return nil
		}
	}

	var isDraggable: Bool = true

	// Copy GamePieces
	func draggingSession(_ session: NSDraggingSession, sourceOperationMaskFor context: NSDraggingContext) -> NSDragOperation {
		return .copy
	}

	override func mouseDown(with event: NSEvent) {
		guard isDraggable else { return }
		
		guard let player = self.player else {
			print("Error: no Player was set. Check the 'Player String' in Interface Builder.")
			return
		}

		// 1. Erstelle das GamePiece-Objekt
		let gamePiece = GamePiece(player: player, sourceIndex: nil)

		// 2. Erstelle das Datenpaket
		let pasteboardItem = NSPasteboardItem()
		guard let data = try? JSONEncoder().encode(gamePiece) else { return }
		pasteboardItem.setData(data, forType: gamePieceDragDataType)

		// 3. Erstelle das sichtbare Drag-Item
		let draggingItem = NSDraggingItem(pasteboardWriter: pasteboardItem)

		// 4. Erstelle ein Snapshot-Bild der View für das "Geisterbild"
		guard let imageRepresentation = self.bitmapImageRepForCachingDisplay(in: self.bounds) else { return }
		self.cacheDisplay(in: self.bounds, to: imageRepresentation)
		let image = NSImage(size: self.bounds.size)
		image.addRepresentation(imageRepresentation)

		draggingItem.setDraggingFrame(self.bounds, contents: image)

		// 5. Starte die Drag-Session
		beginDraggingSession(with: [draggingItem], event: event, source: self)
	}
}
