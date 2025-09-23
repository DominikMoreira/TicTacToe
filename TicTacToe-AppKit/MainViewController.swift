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

	@IBOutlet weak var statusLabel: NSTextField!
	@IBAction func gameButton(_ sender: NSButton) {
		tictac.buttonPressed(i: sender.tag)
	}



	// Hier speichern wir unsere "Abonnements" auf die Änderungen der GameLogic
	private var cancellables = Set<AnyCancellable>()

	override func viewDidLoad() {
		super.viewDidLoad()

		// Richte die Kommunikation zwischen Controller und Model ein
		bindToGameLogic()

		// Do view setup here.
	}

	private func bindToGameLogic() {
		// StatusLabel
		tictac.$activePlayer
			.receive(on: DispatchQueue.main)
			.sink { [weak self] player in
				self?.statusLabel.stringValue = "Player \(player.rawValue)'s turn"
			}
			.store(in: &cancellables)

	}
}
