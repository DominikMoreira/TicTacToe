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

	// Outlets: references to UI Elements
	@IBOutlet weak var statusLabel: NSTextField!

	// Actions: methods that run user interactions
	@IBAction func boardButtonTapped(_ sender: NSButton) {
		let buttonIndex = sender.tag
		print("Button with tag \(buttonIndex) tapped")
		tictac.buttonPressed(i: buttonIndex)
		updateUI()

	}
	@IBAction func resetButtonTapped(_ sender: NSButton) {
		print("Reset button tapped")
	}
	override func viewDidLoad() {
		super.viewDidLoad()
		// Do view setup here.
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
//		statusLabel.stringValue = tictac.activePlayer
	}
}
