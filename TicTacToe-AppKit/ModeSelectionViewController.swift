//
//  ModeSelectionViewController.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 30.09.25.
//

import Cocoa

protocol ModeSelectionDelegate: AnyObject {
	func didSelectMode(mode: String)
}

class ModeSelectionViewController: NSViewController {

	@IBOutlet weak var modeControl: NSSegmentedControl!

	weak var delegate: ModeSelectionDelegate?

	override func viewDidLoad() {
        super.viewDidLoad()
        // Do view setup here.
		modeControl.selectedSegment = 0 // Tap as standard
    }

	@IBAction func confirmSelection(_ sender: Any) {
		let selectedMode = modeControl.selectedSegment == 0 ? "tap" : "drag"
		print("Game Mode choosen: \(selectedMode)")
		delegate?.didSelectMode(mode: selectedMode)
	}
	
}
