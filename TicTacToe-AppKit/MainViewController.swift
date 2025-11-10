//
//  MainViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 22.09.25.
//

import Cocoa

protocol MainViewControllerDelegate: AnyObject {
	func didRequestModeSelection()
}

class MainViewController: NSViewController {
	weak var delegate: MainViewControllerDelegate?

	private let scoreModel: ScoreModelObjC
	private let tictacModel: TicTacModel
	private let timerModel: TimerModelSwiftAdapter

	init(tictacModel: TicTacModel, scoreModel: ScoreModelObjC, timerModel: TimerModelSwiftAdapter) {
		self.scoreModel = scoreModel
		self.timerModel = timerModel
		self.tictacModel = tictacModel

		super.init(nibName: "MainViewController", bundle: nil)
	}

	required init?(coder: NSCoder) {
		fatalError("init(coder:) has not been implemented")
	}

	private let timeFormatter: DateComponentsFormatter = {
		let formatter = DateComponentsFormatter()
		formatter.allowedUnits = [.minute, .second]
		formatter.zeroFormattingBehavior = .pad
		return formatter
	}()

	@IBOutlet weak var boardContainerView: NSView!
	private var tapBoardVC: TapBoardViewController?
	private var dragAndDropVC: DragAndDropViewController?
	private var activeBoardController: NSViewController?

	// Outlets: references to UI Elements
	@IBOutlet weak var statusLabel: NSTextField!
	@IBOutlet weak var xTimerLabel: NSTextField!
	@IBOutlet weak var oTimerLabel: NSTextField!
	@IBOutlet weak var xScoreBox: NSBox!
	@IBOutlet weak var oScoreBox: NSBox!
	@IBOutlet weak var xScoreLabel: NSTextField!
	@IBOutlet weak var oScoreLabel: NSTextField!
	@IBOutlet weak var scoreBox: NSBox!
	@IBOutlet weak var resetButton: NSButton!
	@IBOutlet weak var confirmButton: NSButton!
	@IBOutlet weak var cancelButton: NSButton!

	override func viewDidLoad() {
		super.viewDidLoad()

		// KVO Observer registrieren
		tictacModel.addObserver(self, forKeyPath: "board", options: [.initial, .new], context: nil)
		tictacModel.addObserver(self, forKeyPath: "tempBoard", options: [.initial, .new], context: nil)
		tictacModel.addObserver(self, forKeyPath: "activePlayer", options: [.initial, .new], context: nil)
		tictacModel.addObserver(self, forKeyPath: "activeAlert", options: [.initial, .new], context: nil)
		tictacModel.addObserver(self, forKeyPath: "hasPendingMoves", options: [.initial, .new], context: nil)

		// UI vorbereiten
		confirmButton.isHidden = true
		cancelButton.isHidden = true

		updateUI()

		// Score UI Styling
		scoreBox.cornerRadius = 10.0
		xScoreBox.fillColor = NSColor(calibratedRed: 0.8, green: 0.9, blue: 1.0, alpha: 1.0)
		xScoreBox.cornerRadius = 10.0
		oScoreBox.fillColor = NSColor(calibratedRed: 1.0, green: 0.85, blue: 0.85, alpha: 1.0)
		oScoreBox.cornerRadius = 10.0

		timerModel.reset()
		styleLabel(statusLabel)
		styleButton(resetButton)
	}

	deinit {
		tictacModel.removeObserver(self, forKeyPath: "board")
		tictacModel.removeObserver(self, forKeyPath: "tempBoard")
		tictacModel.removeObserver(self, forKeyPath: "activePlayer")
		tictacModel.removeObserver(self, forKeyPath: "activeAlert")
		tictacModel.removeObserver(self, forKeyPath: "hasPendingMoves")
	}

	// KVO Callback
	override func observeValue(forKeyPath keyPath: String?, of object: Any?,
							   change: [NSKeyValueChangeKey : Any]?,
							   context: UnsafeMutableRawPointer?) {
		guard let keyPath = keyPath, object as? TicTacModel === tictacModel else {
			super.observeValue(forKeyPath: keyPath, of: object, change: change, context: context)
			return
		}
		DispatchQueue.main.async { [weak self] in
			guard let self = self else { return }
			switch keyPath {
			case "board", "tempBoard":
				self.updateUI()
//			case "activePlayer":
//				self.handleActivePlayerChange()
			case "activeAlert":
				if let alert = self.tictacModel.activeAlert {
					self.showAlert(for: alert)
				}
			case "hasPendingMoves":
				self.confirmButton.isHidden = !self.tictacModel.hasPendingMoves
				self.cancelButton.isHidden = !self.tictacModel.hasPendingMoves
			default:
				break
			}
		}
	}

	func updateUI() {
		statusLabel.stringValue = "Player \(tictacModel.activePlayer.rawValue)'s Turn"
		xScoreLabel.stringValue = "\(scoreModel.xWins)"
		oScoreLabel.stringValue = "\(scoreModel.oWins)"

		// Translatiere NSArray in [PlayerObject?]
		let board: [PlayerObject?] = tictacModel.board.map { element in
			if let num = element as? NSNumber {
				return PlayerObject(rawValue: num.intValue)
			}
			return nil
		}

		let tempBoard: [PlayerObject?] = tictacModel.tempBoard.map { element in
			if let num = element as? NSNumber {
				return PlayerObject(rawValue: num.intValue)
			}
			return nil
		}

		tapBoardVC?.updateBoard(board: board, tempBoard: tempBoard)
		dragAndDropVC?.updateBoard(board: board, tempBoard: tempBoard)
	}


//	private func handleActivePlayerChange() {
//		let isPlayerXTurn = (tictacModel.activePlayer == .X)
//		gamePieceBoxPlayerX.isDraggable = isPlayerXTurn
//		gamePieceBoxPlayerO.isDraggable = !isPlayerXTurn
//		gamePieceBoxPlayerX.alphaValue = isPlayerXTurn ? 1.0 : 0.5
//		gamePieceBoxPlayerO.alphaValue = !isPlayerXTurn ? 1.0 : 0.5
//	}

	private func showAlert(for alert: GameAlert) {
		let nsAlert = NSAlert()
		nsAlert.messageText = alert.title

		switch alert.type {
		case .playerWon, .draw:
			nsAlert.addButton(withTitle: "NEW GAME")
			nsAlert.addButton(withTitle: "REPLAY")
		case .timeout:
			nsAlert.addButton(withTitle: "NEW GAME")
		@unknown default:
			nsAlert.informativeText = "An unknown error occurred."
			nsAlert.addButton(withTitle: "OK")
		}

		let response = nsAlert.runModal()

		if response == .alertFirstButtonReturn {
			tictacModel.resetGame()
			timerModel.reset()
			timerModel.startTimer(for: .X)
			updateUI()
		}
		if response == .alertSecondButtonReturn {
			let events = tictacModel.buildReplayEvents(tictacModel.moveHistory)
			Task { await tictacModel.replaySimple(events) }
		}

		tictacModel.activeAlert = nil
	}

	@IBAction func resetButtonTapped(_ sender: NSButton) {
		delegate?.didRequestModeSelection()
		tictacModel.resetGame()
		scoreModel.resetScores()
	}

	@IBAction func confirmButtonTapped(_ sender: Any) {
		tictacModel.commitTempMoves()
	}

	@IBAction func cancelButtonTapped(_ sender: Any) {
		tictacModel.clearTempMoves()
	}

	func setupBoard(for mode: String) {
		if let activeController = activeBoardController {
			activeController.view.removeFromSuperview()
			activeController.removeFromParent()
		}
		if mode == "tap" {
			let boardVC = TapBoardViewController()
			boardVC.delegate = self
			self.tapBoardVC = boardVC
			activeBoardController = boardVC
		} else {
			let boardVC = DragAndDropViewController(gameModel: self.tictacModel)
			self.dragAndDropVC = boardVC
			activeBoardController = boardVC
		}
		guard let activeController = activeBoardController else { return }
		addChild(activeController)
		boardContainerView.addSubview(activeController.view)
		activeController.view.frame = boardContainerView.bounds
		activeController.view.autoresizingMask = [.width, .height]
	}

	// UI Styling Helpers
	private func styleLabel(_ label: NSTextField) {
		label.alignment = .center
		label.layer?.cornerRadius = 8
		label.layer?.backgroundColor = NSColor.systemBlue.withAlphaComponent(0.1).cgColor
		label.layer?.masksToBounds = false
		label.layer?.shadowColor = NSColor.black.cgColor
		label.layer?.shadowOffset = CGSize(width: 0, height: -1)
		label.layer?.shadowOpacity = 0.2
		label.layer?.shadowRadius = 3
	}

	private func styleButton(_ button: NSButton) {
		button.wantsLayer = true
		guard let layer = button.layer else { return }
		layer.cornerRadius = 8
		layer.backgroundColor = NSColor.lightGray.cgColor
		layer.masksToBounds = false
		layer.shadowColor = NSColor.black.cgColor
		layer.shadowOffset = CGSize(width: 0, height: -1)
		layer.shadowOpacity = 0.1
		layer.shadowRadius = 3
	}
}

extension MainViewController: TapBoardDelegate {
	func didTapButton(at index: Int) {
		if !timerModel.isRunning {
			timerModel.startTimer(for: tictacModel.activePlayer)
		}
		tictacModel.buttonPressed(at: index)
	}
}
