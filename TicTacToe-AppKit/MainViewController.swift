//
//  MainViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 22.09.25.
//
import Cocoa
import Combine

class MainViewController: NSViewController {
	private var tictac = TicTacModel()
	let timerModel = TimerModel(startingSeconds: 30)
	private var score = ScoreModel()
	private var cancelables = Set<AnyCancellable>()

	// Outlets: references to UI Elements
	@IBOutlet weak var statusLabel: NSTextField!
	@IBOutlet weak var xTimerLabel: NSTextField!
	@IBOutlet weak var oTimerLabel: NSTextField!

	// Actions: methods that run user interactions
	@IBAction func boardButtonTapped(_ sender: NSButton) {
		let buttonIndex = sender.tag

		// Start timer on first moves
		if !timerModel.isRunning {
			print("Start timer")
			timerModel.startTimer(active: tictac.activePlayer)
		}

		// Button clicked
		tictac.buttonPressed(i: buttonIndex)

		// switch timer to next player
		timerModel.switchPlayer()

		// update UI
		updateUI()
	}

	@IBAction func resetButtonTapped(_ sender: NSButton) {
		print("Reset button tapped")
		tictac.resetGame()
		updateUI()
//		score.resetScores()
		timerModel.reset()
		timerModel.startTimer(active: .X)
	}
	
	override func viewDidLoad() {
		super.viewDidLoad()
		// Do view setup here.
		setupSubscribers()
		updateUI()
	}

	// Update UI
	func updateUI() {
		for i in 0..<tictac.board.count {
			let button = self.view.viewWithTag(i) as! NSButton

			if let player = tictac.board[i] {
				// There is a piece on the board at this position
				let title = (player == .X) ? "X" : "O"
				button.title = title
				button.isEnabled = false
			} else {
				// This spot is empty
				button.title = ""
				button.isEnabled = true
			}
		}
		// Update statuslabel as well
		statusLabel.stringValue = "Player \(tictac.activePlayer.rawValue)´s Turn"

		// update Timerlabels
		xTimerLabel?.stringValue = "Time X: \(timerModel.xRemaining)"
		oTimerLabel?.stringValue = "Time O: \(timerModel.oRemaining)"
	}

	private func setupSubscribers() {
		timerModel.$xRemaining
			.receive(on: RunLoop.main)
			.sink { [weak self] newTime in
				self?.xTimerLabel?.stringValue = "Time X: \(newTime)"
			}
			.store(in: &cancelables)

		timerModel.$oRemaining
			.receive(on: RunLoop.main)
			.sink { [weak self] newTime in
				self?.oTimerLabel?.stringValue = "Time O: \(newTime)"
			}
			.store(in: &cancelables)
	}
}
