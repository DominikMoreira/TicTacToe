//
//  TapBoardViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 07.10.25.
//

import Cocoa

protocol TapBoardDelegate: AnyObject {
	func didTapButton(at index: Int)
}

class TapBoardViewController: NSViewController {

	@IBOutlet weak var button0: NSButton!
	@IBOutlet weak var button1: NSButton!
	@IBOutlet weak var button2: NSButton!
	@IBOutlet weak var button3: NSButton!
	@IBOutlet weak var button4: NSButton!
	@IBOutlet weak var button5: NSButton!
	@IBOutlet weak var button6: NSButton!
	@IBOutlet weak var button7: NSButton!
	@IBOutlet weak var button8: NSButton!

	weak var delegate: TapBoardDelegate?

	// Actions: methods that run user interactions
	@IBAction func boardButtonTapped(_ sender: NSButton) {
		delegate?.didTapButton(at: sender.tag)
	}

	func updateBoard(board: [PlayerObject?], tempBoard: [PlayerObject?]) {
		for i in 0..<board.count {
			guard let button = self.view.viewWithTag(i) as? NSButton else { continue }

			if let player = board[i] {
				let title = player == .X ? "X" : "O"
				button.title = title
				button.isEnabled = false
			} else if let tempPlayer = tempBoard[i] {
				let title = tempPlayer == .X ? "X" : "O"
				button.title = title
				button.isEnabled = false
			} else {
				button.title = ""
				button.isEnabled = true
			}
		}
	}

	override func viewDidLoad() {
		super.viewDidLoad()
		// Do view setup here.
	}
}
