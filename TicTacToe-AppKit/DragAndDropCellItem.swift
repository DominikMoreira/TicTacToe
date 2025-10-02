//
//  DragAndDropCellItem.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 02.10.25.
//

import Cocoa

class DragAndDropCellItem: NSCollectionViewItem {
	// TODO: add Outlets for "X" or "O" or Images (NSTextField or NSImageView)

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do view setup here.
        view.wantsLayer = true
        view.layer?.backgroundColor = NSColor.red.cgColor
    }
    
}
