//
//  DragAndDropViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 01.10.25.
//

import Cocoa

private let gamePieceDragDataType = NSPasteboard.PasteboardType("com.tictactoe.gamepiece")

class DragAndDropViewController: NSViewController, NSCollectionViewDelegate, NSCollectionViewDataSource {

	@IBOutlet weak var collectionView: NSCollectionView!
	@IBOutlet var boardBackground: NSView!
	@IBOutlet weak var gamePieceBoxPlayerX: DraggableView!
	@IBOutlet weak var gamePieceBoxPlayerO: DraggableView!

	private let gameModel: NSObject & TicTacModelProtocol

	init(gameModel: NSObject & TicTacModelProtocol) {
		self.gameModel = gameModel
		super.init(nibName: "DragAndDropViewController", bundle: nil)
	}

	@available(*, unavailable)
	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	override func viewDidLoad() {
		super.viewDidLoad()

		boardBackground.wantsLayer = true
		boardBackground.layer?.backgroundColor = NSColor.black.cgColor

		collectionView.backgroundColors = [NSColor.clear]
		collectionView.delegate = self
		collectionView.dataSource = self

		let flowLayout = NSCollectionViewFlowLayout()
		flowLayout.itemSize = NSSize(width: 100.0, height: 100.0)
		flowLayout.minimumInteritemSpacing = 4.0
		flowLayout.minimumLineSpacing = 4.0
		flowLayout.sectionInset = .init(top: 0, left: 0, bottom: 0, right: 0)
		collectionView.collectionViewLayout = flowLayout

		let nib = NSNib(nibNamed: "DragAndDropCellItem", bundle: nil)
		collectionView.register(nib, forItemWithIdentifier: NSUserInterfaceItemIdentifier("DragAndDropCellItem"))

		collectionView.registerForDraggedTypes([gamePieceDragDataType])

		gamePieceBoxPlayerX.wantsLayer = true
		gamePieceBoxPlayerX.layer?.backgroundColor = NSColor.systemBlue.cgColor
		gamePieceBoxPlayerO.wantsLayer = true
		gamePieceBoxPlayerO.layer?.backgroundColor = NSColor.systemRed.cgColor

		addObservers()
	}

	deinit {
		removeObservers()
	}

	// MARK: - KVO

	private func addObservers() {
		gameModel.addObserver(self, forKeyPath: "board", options: [.initial, .new], context: nil)
		gameModel.addObserver(self, forKeyPath: "tempBoard", options: [.initial, .new], context: nil)
		gameModel.addObserver(self, forKeyPath: "activePlayer", options: [.initial, .new], context: nil)
	}

	private func removeObservers() {
		gameModel.removeObserver(self, forKeyPath: "board")
		gameModel.removeObserver(self, forKeyPath: "tempBoard")
		gameModel.removeObserver(self, forKeyPath: "activePlayer")
	}

	override func observeValue(forKeyPath keyPath: String?,
								of object: Any?,
								change: [NSKeyValueChangeKey : Any]?,
								context: UnsafeMutableRawPointer?) {
		DispatchQueue.main.async { [weak self] in
			guard let self = self, let keyPath = keyPath else { return }

			switch keyPath {
			case "board", "tempBoard":
				self.collectionView.reloadData()
			case "activePlayer":
				let isPlayerXTurn = (self.gameModel.activePlayer == .X)
				self.gamePieceBoxPlayerX.isDraggable = isPlayerXTurn
				self.gamePieceBoxPlayerO.isDraggable = !isPlayerXTurn
				self.gamePieceBoxPlayerX.alphaValue = isPlayerXTurn ? 1.0 : 0.5
				self.gamePieceBoxPlayerO.alphaValue = !isPlayerXTurn ? 1.0 : 0.5
			default:
				break
			}
		}
	}

	// MARK: - CollectionView DataSource & Delegate

	func updateBoard(board: [PlayerObject?], tempBoard: [PlayerObject?]) {
		collectionView.reloadData()
	}

	func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
		return gameModel.board.count
	}

	func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
		let item = collectionView.makeItem(withIdentifier: NSUserInterfaceItemIdentifier("DragAndDropCellItem"), for: indexPath) as! DragAndDropCellItem

		// Convert NSArray elements to PlayerObject? safely
		let boardElement = gameModel.board[indexPath.item]
		if let num = boardElement as? NSNumber {
			let player = PlayerObject(rawValue: num.intValue)
			item.configure(with: player, isTemporary: false)
		} else {
			let tempElement = gameModel.tempBoard[indexPath.item]
			if let num = tempElement as? NSNumber {
				let tempPlayer = PlayerObject(rawValue: num.intValue)
				item.configure(with: tempPlayer, isTemporary: true)
			} else {
				item.configure(with: nil)
			}
		}

		return item
	}

	// MARK: - Drag & Drop

	func collectionView(_ collectionView: NSCollectionView,
						validateDrop draggingInfo: NSDraggingInfo,
						proposedIndexPath: AutoreleasingUnsafeMutablePointer<NSIndexPath>,
						dropOperation: UnsafeMutablePointer<NSCollectionView.DropOperation>) -> NSDragOperation {

		let idx = proposedIndexPath.pointee.item

		// Cell is free if neither board nor tempBoard contains a NSNumber at idx (both are NSNull)
		let isBoardOccupied = gameModel.board[idx] is NSNumber
		let isTempOccupied = gameModel.tempBoard[idx] is NSNumber

		if !isBoardOccupied && !isTempOccupied {
			dropOperation.pointee = .on
			return .copy
		}
		return []
	}

	func collectionView(_ collectionView: NSCollectionView,
						acceptDrop draggingInfo: NSDraggingInfo,
						indexPath: IndexPath,
						dropOperation: NSCollectionView.DropOperation) -> Bool {
		// Let the model enforce rules and add a temporary move at the destination
		gameModel.addTempMove(at: indexPath.item)
		return true
	}
}
