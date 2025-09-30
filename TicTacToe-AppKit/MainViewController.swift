//
//  MainViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 22.09.25.
//
import Cocoa
import Combine

class MainViewController: NSViewController {
	private let scoreModel: ScoreModel
	private let tictacModel: TicTacModel
	private let timerModel: TimerModel

	init() {
		// create BusinessLogic Models
		self.scoreModel = ScoreModel()
		self.tictacModel = TicTacModel(scoreModel: self.scoreModel)
		self.timerModel = TimerModel(startingSeconds: 10)

		// call init of app delegate?
		super.init(nibName: nil, bundle: nil)
	}

	@available(*, unavailable)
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

	// Outlets: references to UI Elements
	@IBOutlet weak var statusLabel: NSTextField!
	@IBOutlet weak var xTimerLabel: NSTextField!
	@IBOutlet weak var oTimerLabel: NSTextField!
	@IBOutlet weak var xScoreBox: NSBox!
	@IBOutlet weak var oScoreBox: NSBox!
	@IBOutlet weak var xScoreLabel: NSTextField!
	@IBOutlet weak var oScoreLabel: NSTextField!
	@IBOutlet weak var scoreBox: NSBox!
	@IBOutlet weak var boardGridView: NSGridView!

	@IBOutlet weak var button0: NSButton!
	@IBOutlet weak var button1: NSButton!
	@IBOutlet weak var button2: NSButton!
	@IBOutlet weak var button3: NSButton!
	@IBOutlet weak var button4: NSButton!
	@IBOutlet weak var button5: NSButton!
	@IBOutlet weak var button6: NSButton!
	@IBOutlet weak var button7: NSButton!
	@IBOutlet weak var button8: NSButton!

	// Actions: methods that run user interactions
	@IBAction func boardButtonTapped(_ sender: NSButton) {
		let buttonIndex = sender.tag

		// Start timer on first moves
		if !timerModel.isRunning {
			print("Start timer")
			timerModel.startTimer(active: tictacModel.activePlayer)
		}

		// Button clicked
		tictacModel.buttonPressed(i: buttonIndex)

		// switch timer to next player
		timerModel.switchPlayer()

		// update UI
		updateUI()
	}

	@IBAction func resetButtonTapped(_ sender: NSButton) {
		tictacModel.resetGame()
		scoreModel.resetScores()
		timerModel.reset()


		let startTimeFormatted = timeFormatter.string(from: TimeInterval(timerModel.startingSeconds)) ?? "0:00"
		xTimerLabel.stringValue = startTimeFormatted
		oTimerLabel.stringValue = startTimeFormatted
		xTimerLabel.textColor = NSColor.systemGreen // X always starts
		oTimerLabel.textColor = NSColor.labelColor

		updateUI()

		timerModel.startTimer(active: .X)
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		// Do view setup here.
		setupSubscribers()
		setupBoardSubscriber()
		setupAlertSubscriber()

		// Grid layout
		boardGridView.layer?.backgroundColor = NSColor.black.cgColor
		button0.layer?.backgroundColor = NSColor.white.cgColor
		button1.layer?.backgroundColor = NSColor.white.cgColor
		button2.layer?.backgroundColor = NSColor.white.cgColor
		button3.layer?.backgroundColor = NSColor.white.cgColor
		button4.layer?.backgroundColor = NSColor.white.cgColor
		button5.layer?.backgroundColor = NSColor.white.cgColor
		button6.layer?.backgroundColor = NSColor.white.cgColor
		button7.layer?.backgroundColor = NSColor.white.cgColor
		button8.layer?.backgroundColor = NSColor.white.cgColor

		updateUI()

		// Score box preparation
		scoreBox.cornerRadius = 10.0
		xScoreBox.fillColor = NSColor(calibratedRed: 0.8, green: 0.9, blue: 1.0, alpha: 1.0)
		xScoreBox.cornerRadius = 10.0
		oScoreBox.fillColor = NSColor(calibratedRed: 1.0, green: 0.85, blue: 0.85, alpha: 1.0)
		oScoreBox.cornerRadius = 10.0
	}

	// Update UI
	func updateUI() {
		for i in 0..<tictacModel.board.count {
			guard let button = self.view.viewWithTag(i) as? NSButton else { continue }

			// temp move
			if let player = tictacModel.tempBoard[i] {
				let title = (player == .X) ? "X" : "O"
				button.title = title
				button.bezelColor = .systemYellow
				button.isEnabled = false
			}

			// final move of the board
			else if let player = tictacModel.board[i] {
				let title = (player == .X) ? "X" : "O"
				button.title = title
				button.bezelColor = .controlColor
				button.isEnabled = false
			}

			else {
				button.title = ""
				button.bezelColor = .controlColor
				button.isEnabled = true
			}
		}
		// Update statuslabel as well
		statusLabel.stringValue = "Player \(tictacModel.activePlayer.rawValue)´s Turn"

		// update Timerlabels
		xTimerLabel?.stringValue = "\(timerModel.xRemaining)"
		oTimerLabel?.stringValue = "\(timerModel.oRemaining)"

		// update scores
		xScoreLabel.stringValue = "\(scoreModel.xWins)"
		oScoreLabel.stringValue = "\(scoreModel.oWins)"
	}

	private func setupSubscribers() {
		Publishers.CombineLatest3(timerModel.$xRemaining, timerModel.$oRemaining, timerModel.$current) // combining 3 single publishers into one.
			.receive(on: RunLoop.main)
			.sink { [weak self] (xTime, oTime, activePlayer) in
				guard let self = self else { return }

				// Format time using formatter
				let xFormattedTime = self.timeFormatter.string(from: TimeInterval(xTime)) ?? "0:00"
				let oFormattedTime = self.timeFormatter.string(from: TimeInterval(oTime)) ?? "0:00"

				// update the label text
				self.xTimerLabel.stringValue = xFormattedTime
				self.oTimerLabel.stringValue = oFormattedTime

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

	private func showAlert(for alertType: GameAlert) {
		let alert = NSAlert()
		alert.messageText = alertType.title

		switch alertType {
		case .playerWon:
			alert.addButton(withTitle: "NEW GAME")
			alert.addButton(withTitle: "REPLAY")
		case .draw:
			alert.addButton(withTitle: "NEW GAME")
			alert.addButton(withTitle: "REPLAY")
		case .timeout:
			alert.addButton(withTitle: "NEW GAME")
		}

		let response = alert.runModal()

		// handle response of buttons
		if response == .alertFirstButtonReturn {
			// NEW GAME
			tictacModel.resetGame()
			timerModel.reset()
			timerModel.startTimer(active: .X)
			updateUI()
		}
		if response == .alertSecondButtonReturn {
			// REPLAY
			print("BUTTON REPLAY KLICKED")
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
}
