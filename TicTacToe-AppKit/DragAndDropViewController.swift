//
//  DragAndDropViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 01.10.25.
//

import Cocoa
import Combine

private let gamePieceDragDataType = NSPasteboard.PasteboardType("com.dominikwunderlich.tictactoe.gamepiece")

class DragAndDropViewController: NSViewController, NSCollectionViewDelegate, NSCollectionViewDataSource {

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

		// call subscribers
		setupSubscribers()
	}

	func updateBoard(board: [Player?], tempBoard: [Player?]) {
		collectionView.reloadData()
	}

	func collectionView(_ collectionView: NSCollectionView, numberOfItemsInSection section: Int) -> Int {
		return gameModel.board.count
	}

	func collectionView(_ collectionView: NSCollectionView, itemForRepresentedObjectAt indexPath: IndexPath) -> NSCollectionViewItem {
		let item = collectionView.makeItem(withIdentifier: NSUserInterfaceItemIdentifier("DragAndDropCellItem"), for: indexPath) as! DragAndDropCellItem

		// 1. is there a permanent piece
		if let player = gameModel.board[indexPath.item] {
			item.configure(with: player, isTemporary: false)
		}
		// 2. if not, check if tempPiece is here
		else if let tempPlayer = gameModel.tempBoard[indexPath.item] {
			// Diese Zeile ist der Schlüssel!
			item.configure(with: tempPlayer, isTemporary: true)
		}
		// 3. otherwise field is empty
		else {
			item.configure(with: nil)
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
	func collectionView(_ collectionView: NSCollectionView, acceptDrop draggingInfo: NSDraggingInfo, indexPath: IndexPath, dropOperation: NSCollectionView.DropOperation) -> Bool {

		// accepDrop calls gameModel.addTempMove() which causes the published var tempBoard to be updated.
		// The subscriber receives this and calls reloadData (updateBoard). The collectionView creates the new cells
		// and calls itemForRepresentedObjectAt.

		gameModel.addTempMove(at: indexPath.item)

		return true
	}

	private func setupSubscribers() {
		let boardPublisher = gameModel.$board
		let tempBoardPublisher = gameModel.$tempBoard

		Publishers.Merge(boardPublisher, tempBoardPublisher)
			.receive(on: RunLoop.main)
			.sink { [weak self] _ in
				self?.collectionView.reloadData()
			}
			.store(in: &cancellables)

		gameModel.$activePlayer
			.receive(on: RunLoop.main)
			.sink { [weak self] activePlayer in
				let isPlayerXTurn = (activePlayer == .X)

				// Make GamePiece DragBoxes draggable
				self?.gamePieceBoxPlayerX.isDraggable = isPlayerXTurn
				self?.gamePieceBoxPlayerO.isDraggable = !isPlayerXTurn
				// Change opacity to make more visuable which turn it is
				self?.gamePieceBoxPlayerX.alphaValue = isPlayerXTurn ? 1.0 : 0.5
				self?.gamePieceBoxPlayerO.alphaValue = !isPlayerXTurn ? 1.0 : 0.5
			}
			.store(in: &cancellables)
	}
}

