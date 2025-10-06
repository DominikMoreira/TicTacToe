//
//  DragAndDropViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 01.10.25.
//

import Cocoa

private let dragDataType = NSPasteboard.PasteboardType("com.dominikwunderlich.tictactoe.draganddrop")

class DragAndDropViewController: NSViewController, NSCollectionViewDelegate, NSCollectionViewDataSource {
	@IBOutlet weak var collectionView: NSCollectionView!
	@IBOutlet var boardBackground: NSView!
	
	override func viewDidLoad() {
		super.viewDidLoad()
		// Do view setup here.
		print("DragAndDropViewController loaded")

		// Custom View
		boardBackground.wantsLayer = true
		boardBackground.layer?.backgroundColor = NSColor.black.cgColor

		collectionView.backgroundColors = [NSColor.clear]
		collectionView.delegate = self
		collectionView.dataSource = self

		// Layout
		let flowLayout = NSCollectionViewFlowLayout()
		flowLayout.itemSize = NSSize(width: 100.0, height: 100.0)
		flowLayout.minimumInteritemSpacing = 4.0
		flowLayout.minimumLineSpacing = 4.0
		flowLayout.sectionInset = .init(top: 0, left: 0, bottom: 0, right: 0)
		collectionView.collectionViewLayout = flowLayout

		let nib = NSNib(nibNamed: "DragAndDropCellItem", bundle: nil)
		collectionView.register(nib, forItemWithIdentifier: NSUserInterfaceItemIdentifier("DragAndDropCellItem"))

		// allow dragging for collectionView
		collectionView.setDraggingSourceOperationMask(.move, forLocal: true)
	}

	// Data source
	func numberOfSections(in collectionView: NSCollectionView) -> Int {
		return 1
	}

	func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
		return 9
	}

	func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
			let item = collectionView.makeItem(withIdentifier: NSUserInterfaceItemIdentifier("DragAndDropCellItem"), for: indexPath) as! DragAndDropCellItem

			// Hier würdest du normalerweise basierend auf deinem GameLogic-Modell
			// entscheiden, ob ein 'X', 'O' oder nichts angezeigt wird.
			// item.gamePiece = yourGameModel.piece(at: indexPath.item)
			return item
		}

	// Dragging
	func collectionView(_ collectionView: NSCollectionView, pasteboardWriterForItemAt indexPath: IndexPath) -> NSPasteboardWriting? {
		print("Start dragging for cell at Index \(indexPath.item)")

		// create package
		let pasteBoardItem = NSPasteboardItem()

		// Put index into package
		pasteBoardItem.setString("\(indexPath.item)", forType: dragDataType)

		// return package
		return pasteBoardItem
	}
}
