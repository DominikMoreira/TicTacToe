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

	private var cancellable: AnyCancellable?

	init(gameLogic: TicTacModel) {
		self.gameLogic = gameLogic

		// Wrap the existing Objective-C timer model so SwiftUI can observe it.
		self.timerAdapter = TimerModelSwiftAdapter(timerModel: gameLogic.timerModel)

		self.cancellable = gameLogic.publisher(for: \.lastUpdateTime)
			.receive(on: RunLoop.main)
			.sink { [weak self] _ in
				self?.objectWillChange.send()
			}
	}
}
