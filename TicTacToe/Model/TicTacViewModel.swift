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

	private var cancellable: AnyCancellable?

	init(gameLogic: TicTacModel) {
			self.gameLogic = gameLogic

			self.cancellable = gameLogic.publisher(for: \.lastUpdateTime)
				.receive(on: RunLoop.main)
				.sink { [weak self] _ in
					self?.objectWillChange.send()
				}
		}
}

