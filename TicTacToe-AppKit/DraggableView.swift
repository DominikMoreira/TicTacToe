//
//  DraggableView.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 06.10.25.
//

import Cocoa

private let gamePieceDragDataType = NSPasteboard.PasteboardType("com.tictactoe.gamepiece")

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
		print("DEBUG: start dragging")
		return .copy
	}

	override func mouseDown(with event: NSEvent) {
		guard isDraggable else { return }
		
		guard let player = self.player else {
			print("Error: no Player was set. Check the 'Player String' in Interface Builder.")
			return
		}

		let gamePiece = GamePieceObjC(player: player, sourceIndex: nil)

		// Create drag-item (seeable)
		let draggingItem = NSDraggingItem(pasteboardWriter: gamePiece)

		// Create snapshot-picture of the view for the "ghost-picture"
		guard let imageRepresentation = self.bitmapImageRepForCachingDisplay(in: self.bounds) else { return }
		self.cacheDisplay(in: self.bounds, to: imageRepresentation)
		let image = NSImage(size: self.bounds.size)
		image.addRepresentation(imageRepresentation)

		draggingItem.setDraggingFrame(self.bounds, contents: image)

		// Start drag session
		beginDraggingSession(with: [draggingItem], event: event, source: self)
	}
}
