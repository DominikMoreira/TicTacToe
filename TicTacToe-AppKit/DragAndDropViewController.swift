//
//  DragAndDropViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 01.10.25.
//

import Cocoa

class DragAndDropViewController: NSViewController, NSCollectionViewDelegate, NSCollectionViewDataSource {
	@IBOutlet weak var collectionView: NSCollectionView!

	override func viewDidLoad() {
		super.viewDidLoad()
		// Do view setup here.
		print("DragAndDropViewController loaded")

		collectionView.delegate = self
		collectionView.dataSource = self

		// Layout
		let flowLayout = NSCollectionViewFlowLayout()
		flowLayout.itemSize = NSSize(width: 100.0, height: 100.0)
		flowLayout.minimumInteritemSpacing = 5.0
		flowLayout.minimumLineSpacing = 5.0
		collectionView.collectionViewLayout = flowLayout

		let nib = NSNib(nibNamed: "DragAndDropCellItem", bundle: nil)
		collectionView.register(nib, forItemWithIdentifier: NSUserInterfaceItemIdentifier("DragAndDropCellItem"))

	}
}

extension DragAndDropViewController {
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
}
