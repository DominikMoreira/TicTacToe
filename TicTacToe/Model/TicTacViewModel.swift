//
//  TicTacViewModel.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 07.11.25.
//

import Foundation
import Combine

@MainActor
class TicTacViewModel: ObservableObject {

	let gameLogic: TicTacModel
	let timerAdapter: TimerModelSwiftAdapter

	private var cancellables = Set<AnyCancellable>()

	init(gameLogic: TicTacModel) {
		self.gameLogic = gameLogic

		// Wrap the existing Objective-C timer model so SwiftUI can observe it.
		self.timerAdapter = TimerModelSwiftAdapter(timerModel: gameLogic.timerModel)

		// Bridge KVO properties from the Obj-C model to SwiftUI updates.
		self.setupKVOBridges()
	}

	// Subscribes to all relevant KVO-compliant properties of TicTacModel
	private func setupKVOBridges() {
		func subscribe<Value>(_ keyPath: KeyPath<TicTacModel, Value>) {
			gameLogic.publisher(for: keyPath)
				.receive(on: RunLoop.main)
				.sink { [weak self] _ in
					self?.objectWillChange.send()
				}
				.store(in: &cancellables)
		}

		// Arrays / Collections
		subscribe(\.board)
		subscribe(\.tempBoard)
		subscribe(\.moveHistory)

		// Game state flags and values
		subscribe(\.activePlayer)
		subscribe(\.winner)
		subscribe(\.hasWon)
		subscribe(\.isDrawFlag)
		subscribe(\.confettiCount)
		subscribe(\.hasPendingMoves)
		subscribe(\.gameMode)

		// Alerts
		subscribe(\.activeAlert)

		// Models
		subscribe(\.scoreModel)
		subscribe(\.timerModel)
	}
}
