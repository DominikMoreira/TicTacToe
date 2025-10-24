//
//  DragAndDropCellItem.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 10.10.25.
//

import Cocoa

class DragAndDropCellItem: NSCollectionViewItem {

	@IBOutlet weak var playerLabel: NSTextField!

	override func viewDidLoad() {
        super.viewDidLoad()
        // Do view setup here.
		view.wantsLayer = true
    }

	func configure(with player: PlayerObject?, isTemporary: Bool = false) {
		if let player = player {
			playerLabel.stringValue = player == .X ? "X" : "O"

			let baseColor = player == .X ? NSColor.systemBlue : NSColor.systemRed

			if isTemporary {
				// temp move
				view.layer?.backgroundColor = baseColor.withAlphaComponent(0.75).cgColor
				playerLabel.textColor = NSColor.lightGray
			} else {
				// commited move
				view.layer?.backgroundColor = baseColor.cgColor
				playerLabel.textColor = NSColor.white
			}
		} else {
			playerLabel.stringValue = ""
			view.layer?.backgroundColor = NSColor.white.cgColor
		}
	}

}
