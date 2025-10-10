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

	func configure(with player: Player?) {
		if let player = player {
			playerLabel.stringValue = player == .X ? "X" : "O"
			view.layer?.backgroundColor = player == .X ? NSColor.systemBlue.cgColor : NSColor.systemRed.cgColor
		} else {
			playerLabel.stringValue = ""
			view.layer?.backgroundColor = NSColor.white.cgColor
		}
	}

}
