//
//  TimerModelSwiftAdapter.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 22.10.25.
//

import Foundation
import Combine

final class TimerModelSwiftAdapter: NSObject, ObservableObject, TimerModelDelegate {

	private let timerModel: TimerModelProtocol

	// @Published Properties für die SwiftUI-View
	@Published var isRunning: Bool = false
	@Published var isTimeout: Bool = false
	@Published private(set) var current: PlayerObject = .X
	@Published var xRemaining: Int = 0
	@Published var oRemaining: Int = 0

	init(timerModel: TimerModelProtocol) {
		self.timerModel = timerModel
		super.init()

		// Sich selbst als Manager registrieren.
		self.timerModel.delegate = self

		// Einmalig die Startwerte synchronisieren.
		self.updatePublishedProperties(from: timerModel)
	}

	// Dies ist die Methode, die vom Objective-C-Code aufgerufen wird!
	func timerDidChangeState(_ timer: TimerModelProtocol) {
		// Stelle sicher, dass UI-Updates auf dem Haupt-Thread passieren.
		DispatchQueue.main.async {
			self.updatePublishedProperties(from: timer)
		}
	}

	// Private Hilfsmethode, um den Code sauber zu halten.
	private func updatePublishedProperties(from timer: TimerModelProtocol) {
		self.isRunning = timer.isRunning
		self.isTimeout = timer.isTimeout
		self.current = timer.current
		self.xRemaining = timer.xRemaining
		self.oRemaining = timer.oRemaining
	}

	// Öffentliche Methoden, die die Aufrufe an das Obj-C-Modell weiterleiten.
	func startTimer(for player: PlayerObject) {
		timerModel.startTimer(player)
	}

	func pause() {
		timerModel.pause()
	}

	func switchPlayer() {
		timerModel.switchPlayer()
	}

	func reset() {
		timerModel.reset()
	}
}
