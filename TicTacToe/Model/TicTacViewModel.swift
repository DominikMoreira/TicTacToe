//
//  TicTacViewModel.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 07.11.25.
//

import Foundation
import Combine

@MainActor
final class TicTacViewModel: NSObject, ObservableObject {

	let gameLogic: TicTacModelProtocol
	let timerAdapter: TimerModelSwiftAdapter

	private var cancellables = Set<AnyCancellable>()

	// register KVO using string key paths because Combine’s
	// publisher(for:) with KeyPath<T, Value> requires a concrete root type.
	private let observedKeys: [String] = [
		"board",
		"tempBoard",
		"moveHistory",
		"activePlayer",
		"winner",
		"hasWon",
		"isDrawFlag",
		"confettiCount",
		"hasPendingMoves",
		"gameMode",
		"activeAlert",
		"scoreModel",
		"timerModel"
	]

	init(gameLogic: TicTacModelProtocol) {
		self.gameLogic = gameLogic
		self.timerAdapter = TimerModelSwiftAdapter(timerModel: gameLogic.timerModel)
		super.init() // Before using KVO Methods --> call init of NSObject

		// Bridge KVO properties from the Obj-C model to SwiftUI updates.
		self.addKVOObservers()

		// Bridge timeout -> GameAlert since TicTacModel doesn't receive timer delegate callbacks in SwiftUI.
		self.bindTimerForTimeoutAlert()
	}

	// MARK: - KVO bridging
	private func addKVOObservers() {
		guard let obj = gameLogic as? NSObject else {
			print("gameLogic is not observable")
			return
		}

		for key in observedKeys {
			obj.addObserver(self,
							forKeyPath: key,
							options: [.initial, .new],
							context: nil)
		}
	}

	private func removeKVOObservers() {
		guard let obj = gameLogic as? NSObject else {
			print("Failed in removeKVOObservers - TicTacViewModel.swift")
			return
		}

		for key in observedKeys {
			obj.removeObserver(self,
							   forKeyPath: key)
		}
	}

	// KVO callback: just notify SwiftUI that something changed.
	override func observeValue(forKeyPath keyPath: String?,
							   of object: Any?,
							   change: [NSKeyValueChangeKey : Any]?,
							   context: UnsafeMutableRawPointer?) {
		DispatchQueue.main.async { [weak self] in
			self?.objectWillChange.send()
		}
	}

	// MARK: - Combine bridging for timeout -> GameAlert
	private func bindTimerForTimeoutAlert() {
		timerAdapter.$isTimeout
			.receive(on: RunLoop.main)
			.sink { [weak self] isTimeout in
				guard let self = self else { return }
				if isTimeout, self.gameLogic.activeAlert == nil {
					self.gameLogic.activeAlert = GameAlert.timeout()
				}
			}
			.store(in: &cancellables)
	}
}
