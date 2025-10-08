//
//  DragAndDropViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 01.10.25.
//

import Cocoa
import Combine

protocol DragAndDropDelegate: AnyObject {
	func didDropPiece(at index: Int)
}

private let gamePieceDragDataType = NSPasteboard.PasteboardType("com.dominikwunderlich.tictactoe.gamepiece")

class DragAndDropViewController: NSViewController, NSCollectionViewDelegate, NSCollectionViewDataSource {
	weak var delegate: DragAndDropDelegate?

	@IBOutlet weak var collectionView: NSCollectionView!
	@IBOutlet var boardBackground: NSView!
	@IBOutlet weak var gamePieceBoxPlayerX: DraggableView!
	@IBOutlet weak var gamePieceBoxPlayerO: DraggableView!

	// Logic from TicTacModel
	private let gameModel: TicTacModel

	init(gameModel: TicTacModel) {
		self.gameModel = gameModel
		super.init(nibName: "DragAndDropViewController", bundle: nil)
	}

	@available(*, unavailable)
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	private var cancellables = Set<AnyCancellable>()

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

		// register CollectionView to watch for GamePieces
		collectionView.registerForDraggedTypes([(gamePieceDragDataType)])

		// Setup gamePieceBoxes
		gamePieceBoxPlayerX.wantsLayer = true
		gamePieceBoxPlayerX.layer?.backgroundColor = NSColor.systemBlue.cgColor
		gamePieceBoxPlayerO.wantsLayer = true
		gamePieceBoxPlayerO.layer?.backgroundColor = NSColor.systemRed.cgColor
	}

	func updateBoard(board: [Player?], tempBoard: [Player?]) {
		collectionView.reloadData()
	}

	func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
		return gameModel.board.count
	}

	func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
		let item = collectionView.makeItem(withIdentifier: NSUserInterfaceItemIdentifier("DragAndDropCellItem"), for: indexPath) as! DragAndDropCellItem
		if let player  = gameModel.board[indexPath.item] {
			// place to change label and color
			item.view.layer?.backgroundColor = (player == .X) ? NSColor.systemBlue.cgColor : NSColor.systemRed.cgColor
		} else if let tempPlayer = gameModel.tempBoard[indexPath.item] {
			// Optional: visualize temp moves with a lighter color similar to SwiftUI version
			let color = (tempPlayer == .X) ? NSColor.systemBlue.withAlphaComponent(0.6) : NSColor.systemRed.withAlphaComponent(0.6)
			item.view.layer?.backgroundColor = color.cgColor
		} else {
			item.view.layer?.backgroundColor = NSColor.lightGray.cgColor
		}
		return item
	}

	// MARK: - Drop-Logic
	func collectionView(_ collectionView: NSCollectionView, validateDrop
						draggingInfo: NSDraggingInfo, proposedIndexPath: AutoreleasingUnsafeMutablePointer<NSIndexPath>,
						dropOperation: UnsafeMutablePointer<NSCollectionView.DropOperation>) -> NSDragOperation {
		if gameModel.board[proposedIndexPath.pointee.item] == nil {
			dropOperation.pointee = .on
			return .copy
		}
		return [] // Field occupied - no drop
	}

	// Accept Drop
	func collectionView(_ collectionView: NSCollectionView, acceptDrop
						draggingInfo: NSDraggingInfo, indexPath: IndexPath,
						dropOperation: NSCollectionView.DropOperation) -> Bool {
		guard let data = draggingInfo.draggingPasteboard.data(forType: gamePieceDragDataType),
			  let gamePiece = try? JSONDecoder().decode(GamePiece.self, from: data) else {
			return false
		}
		if gamePiece.player == gameModel.activePlayer {
			delegate?.didDropPiece(at: indexPath.item)
			return true
		}

		return false
	}
}

