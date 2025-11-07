//
//  MainViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 22.09.25.
//
import Cocoa
import Combine

protocol MainViewControllerDelegate: AnyObject {
	func didRequestModeSelection()
}

class MainViewController: NSViewController {
	weak var delegate: MainViewControllerDelegate?

	private let scoreModel: ScoreModelObjC
	private let tictacModel: SwiftTicTacModel_Legacy
	private let timerModel: TimerModelSwiftAdapter

	init(tictacModel: SwiftTicTacModel_Legacy, scoreModel: ScoreModelObjC, timerModel: TimerModelSwiftAdapter) {
		// injected businesslogic --> from AppDelegate
		self.scoreModel = scoreModel
		self.timerModel = timerModel
		self.tictacModel = tictacModel

		// call init of app delegate?
		super.init(nibName: "MainViewController", bundle: nil)
	}

	required init?(coder: NSCoder) {
		fatalError("...")
	}

	private var cancellables = Set<AnyCancellable>()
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
	
	@IBAction func resetButtonTapped(_ sender: NSButton) {
		// call delegate to show GameModeSelection and reset the game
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
		// clear existing controller (if applicable)
		if let activeController = activeBoardController {
			activeController.view.removeFromSuperview()
			activeController.removeFromParent()
		}
		// setup controller based of mode
		if mode == "tap" {
			let boardVC = TapBoardViewController()
			boardVC.delegate = self
			self.tapBoardVC = boardVC
			activeBoardController = boardVC
		} else { // drag
			let boardVC = DragAndDropViewController(gameModel: self.tictacModel)
//			boardVC.delegate = self
			self.dragAndDropVC = boardVC
			activeBoardController = boardVC
		}
		guard let activeController = activeBoardController else { return }

		// add new Controller as Child
		addChild(activeController)
		boardContainerView.addSubview(activeController.view)

		// adjust view of child to size of container
		activeController.view.frame = boardContainerView.bounds
		activeController.view.autoresizingMask = [.width, .height]
	}

	override func viewDidLoad() {
		super.viewDidLoad()
		// Do view setup here.

		// Hide temp-move buttons
		confirmButton.isHidden = true
		cancelButton.isHidden = true

		// Subscriber
		setupSubscribers()
		setupBoardSubscriber()
		setupAlertSubscriber()

		updateUI()

		// Score box preparation
		scoreBox.cornerRadius = 10.0
		xScoreBox.fillColor = NSColor(calibratedRed: 0.8, green: 0.9, blue: 1.0, alpha: 1.0)
		xScoreBox.cornerRadius = 10.0
		oScoreBox.fillColor = NSColor(calibratedRed: 1.0, green: 0.85, blue: 0.85, alpha: 1.0)
		oScoreBox.cornerRadius = 10.0

		// Initialize timer state; the subscriber on activePlayer will start/switch as needed.
		timerModel.reset()

		// update Elements-UI
		styleLabel(statusLabel)
		styleButton(resetButton)
	}

	// Update UI
	func updateUI() {
		// Update statuslabel as well
		statusLabel.stringValue = "Player \(tictacModel.activePlayer.rawValue)´s Turn"

		// update scores
		xScoreLabel.stringValue = "\(scoreModel.xWins)"
		oScoreLabel.stringValue = "\(scoreModel.oWins)"

		// Pass board data to child controller
		if let tapBoard = self.tapBoardVC {
			tapBoard.updateBoard(board: tictacModel.board, tempBoard: tictacModel.tempBoard)
		}
		if let dragBoard = self.dragAndDropVC {
			dragBoard.updateBoard(board: tictacModel.board, tempBoard: tictacModel.tempBoard)
		}
	}

	private func setupSubscribers() {
		tictacModel.$activePlayer
			.receive(on: RunLoop.main)
			.sink { [weak self] newPlayer in
				guard let self = self else { return }

				if self.timerModel.isRunning {
					// Only switch if different to avoid unnecessary delegate churn
					if self.timerModel.current != newPlayer {
						self.timerModel.switchPlayer()
					}
				} else {
					self.timerModel.startTimer(for: newPlayer)
				}
			}
			.store(in: &cancellables)

		Publishers.CombineLatest3(timerModel.$xRemaining, timerModel.$oRemaining, timerModel.$current)
			.receive(on: RunLoop.main)
			.sink { [weak self] (xTime, oTime, activePlayer) in
				guard let self = self else { return }

				// Format time using formatter
				let xFormattedTime = self.timeFormatter.string(from: TimeInterval(xTime)) ?? "0:00"
				let oFormattedTime = self.timeFormatter.string(from: TimeInterval(oTime)) ?? "0:00"

				// update the label text
				self.xTimerLabel.stringValue = xFormattedTime
				self.xTimerLabel.font = NSFont.monospacedSystemFont(ofSize: 28, weight: .bold)
				self.oTimerLabel.stringValue = oFormattedTime
				self.oTimerLabel.font = NSFont.monospacedSystemFont(ofSize: 28, weight: .bold)

				// Update text color based on the active player
				if activePlayer == .X {
					self.xTimerLabel.textColor = NSColor.systemGreen
					self.oTimerLabel.textColor = NSColor.labelColor
				} else {
					self.xTimerLabel.textColor = NSColor.labelColor
					self.oTimerLabel.textColor = NSColor.systemGreen
				}
			}
			.store(in: &cancellables)

		tictacModel.$hasPendingMoves
			.receive(on: RunLoop.main)
			.sink { [weak self] hasMoves in
				self?.confirmButton.isHidden = !hasMoves
				self?.cancelButton.isHidden = !hasMoves
			}
			.store(in: &cancellables)
	}

	private func setupAlertSubscriber() {
		tictacModel.$activeAlert
			.receive(on: RunLoop.main)
			.sink { [weak self] gameAlert in
				// if gameAlert is not nil -> show alert
				if let alertType = gameAlert {
					self?.showAlert(for: alertType)
				}
			}
			.store(in: &cancellables)
	}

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

		// handle response of buttons
		if response == .alertFirstButtonReturn {
			// NEW GAME
			tictacModel.resetGame()
			timerModel.reset()
			timerModel.startTimer(for: .X)
			updateUI()
		}
		if response == .alertSecondButtonReturn {
			// REPLAY
			let events = tictacModel.buildReplayEvents(from: tictacModel.moveHistory)
			Task { await tictacModel.replaySimple(events: events)}

		}
		tictacModel.activeAlert = nil
	}

	private func setupBoardSubscriber() {
		// combine publisher board + tempboard ---> if one changes, the sink block is executed
		Publishers.CombineLatest(tictacModel.$board, tictacModel.$tempBoard)
			.receive(on: RunLoop.main)
			.sink { [weak self] (board, tempBoard) in
				self?.updateUI()
			}
			.store(in: &cancellables)
	}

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

		// Ensure timer is running (it should already be from viewDidLoad)
		if !timerModel.isRunning {
			timerModel.startTimer(for: tictacModel.activePlayer)
		}
		tictacModel.buttonPressed(i: index)
	}
}
