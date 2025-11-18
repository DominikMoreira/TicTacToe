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

	// Fix Appkit Timer Timeout: Forward the delegate callback to another listener (e.g., TicTacModel)
	weak var forwardTarget: TimerModelDelegate?

	// @Published Properties for SwiftUI/AppKit UI
	@Published var isRunning: Bool = false
	@Published var isTimeout: Bool = false
	@Published private(set) var current: PlayerObject = .X
	@Published var xRemaining: Int = 0
	@Published var oRemaining: Int = 0

	init(timerModel: TimerModelProtocol) {
		self.timerModel = timerModel
		super.init()

		// register as delegate
		self.timerModel.delegate = self

		// Sync once inital states
		self.updatePublishedProperties(from: timerModel)
	}

	// Dies ist die Methode, die vom Objective-C-Code aufgerufen wird!
	func timerDidChangeState(_ timer: TimerModelProtocol) {
		// UI-Updates on main-thread
		DispatchQueue.main.async {
			self.updatePublishedProperties(from: timer)
			// Forward to an additional listener (e.g., TicTacModel) so it can set activeAlert on timeout.
			self.forwardTarget?.timerDidChangeState(timer)
		}
	}

	// MARK: Private Method
	private func updatePublishedProperties(from timer: TimerModelProtocol) {
		self.isRunning = timer.isRunning
		self.isTimeout = timer.isTimeout
		self.current = timer.current
		self.xRemaining = timer.xRemaining
		self.oRemaining = timer.oRemaining
	}

	// MARK: - Public Methods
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

