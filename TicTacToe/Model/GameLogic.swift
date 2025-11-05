//
//  GameLogic.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import Foundation
import SwiftUI

// AppKit
import Combine

@MainActor
class SwiftTicTacModel_Legacy: ObservableObject {

	// --- DER NEUE MOTOR: Unser Objective-C Modell ---
	private let objcModel: TicTacModel

	// --- Externe Referenzen (falls woanders gebraucht) ---
	private let scoreModel: ScoreModelObjC
	private let objcTimerModel: TimerModelObjC

	// Subscriptions für die KVO-Brücke
	private var cancellables = Set<AnyCancellable>()

	// --- DIE FASSADE: Alle @Published Properties bleiben! ---
	// Sie sind jetzt "Spiegel" des Objective-C Modells

	// UI/session state
	@Published var selectedGameMode: ObjCInputMode? = nil
	@Published var isShowingModeSelector: Bool = true

	@Published var board: [PlayerObject?] = Array(repeating: nil, count: 9)
	@Published var activePlayer: PlayerObject = .X
	@Published var winner: PlayerObject? = nil
	@Published var hasWon: Bool = false
	@Published var isDrawFlag: Bool = false
	@Published var confettiCount: Int = 0
	@Published var tempBoard: [PlayerObject?] = Array(repeating: nil, count: 9)
	@Published var hasPendingMoves: Bool = false
	@Published var moveHistory: [(index: Int, player: PlayerObject)] = []
	@Published var activeAlert: GameAlert? = nil

	var didCelebrate = false
	var onFirstMove: (() -> Void)?
	private var hasStarted: Bool = false

	// --- NEUER INITIALIZER ---
	init(scoreModel: ScoreModelObjC, timerModel: TimerModelObjC) {
		self.scoreModel = scoreModel
		self.objcTimerModel = timerModel

		// 1. Erstelle das neue Objective-C Modell
		self.objcModel = TicTacModel(scoreModel: scoreModel, timerModel: timerModel)

		// 2. Baue die KVO-Brücken auf - beobachte das Obj-C Modell
		self.setupKVOBridges()
	}

	// --- PRIVATE: KVO-Brücke ---
	private func setupKVOBridges() {
		// Board
		objcModel.publisher(for: \.board)
			.receive(on: DispatchQueue.main)
			.sink { [weak self] newBoard in
				guard let self = self else { return }
				// newBoard ist bereits Array<Any>, kein Optional!
				self.board = newBoard.map { element in
					if let num = element as? NSNumber {
						return PlayerObject(rawValue: num.intValue)
					}
					return nil
				}
			}
			.store(in: &cancellables)

		// TempBoard
		objcModel.publisher(for: \.tempBoard)
			.receive(on: DispatchQueue.main)
			.sink { [weak self] newTempBoard in
				guard let self = self else { return }
				self.tempBoard = newTempBoard.map { element in
					if let num = element as? NSNumber {
						return PlayerObject(rawValue: num.intValue)
					}
					return nil
				}
			}
			.store(in: &cancellables)

		// ActivePlayer
		objcModel.publisher(for: \.activePlayer)
			.receive(on: DispatchQueue.main)
			.assign(to: \.activePlayer, on: self)
			.store(in: &cancellables)

		// Winner (0 bedeutet nil)
		objcModel.publisher(for: \.winner)
			.receive(on: DispatchQueue.main)
			.sink { [weak self] winnerValue in
				self?.winner = (winnerValue.rawValue == 0) ? nil : winnerValue
			}
			.store(in: &cancellables)

		// HasWon
		objcModel.publisher(for: \.hasWon)
			.receive(on: DispatchQueue.main)
			.assign(to: \.hasWon, on: self)
			.store(in: &cancellables)

		// IsDrawFlag
		objcModel.publisher(for: \.isDrawFlag)
			.receive(on: DispatchQueue.main)
			.assign(to: \.isDrawFlag, on: self)
			.store(in: &cancellables)

		// ConfettiCount
		objcModel.publisher(for: \.confettiCount)
			.receive(on: DispatchQueue.main)
			.assign(to: \.confettiCount, on: self)
			.store(in: &cancellables)

		// HasPendingMoves
		objcModel.publisher(for: \.hasPendingMoves)
			.receive(on: DispatchQueue.main)
			.assign(to: \.hasPendingMoves, on: self)
			.store(in: &cancellables)

		// ActiveAlert
		objcModel.publisher(for: \.activeAlert)
			.receive(on: DispatchQueue.main)
			.assign(to: \.activeAlert, on: self)
			.store(in: &cancellables)

		// MoveHistory
		objcModel.publisher(for: \.moveHistory)
			.receive(on: DispatchQueue.main)
			.sink { [weak self] objcHistory in
				guard let self = self, let history = objcHistory as? [MoveHistoryItem] else { return }
				self.moveHistory = history.map { item in
					(index: item.index, player: item.player)
				}
			}
			.store(in: &cancellables)
	}

	// --- ÖFFENTLICHE METHODEN: Alle leiten jetzt an objcModel weiter ---

	func buttonPressed(i: Int) {
		if !hasStarted {
			hasStarted = true
			onFirstMove?()
		}
		objcModel.buttonPressed(at: i)
	}

	func buttonLabel(i: Int) -> String {
		return objcModel.buttonLabel(i)
	}

	func resetGame() {
		hasStarted = false
		objcModel.resetGame()
	}

	func addTempMove(at index: Int) {
		objcModel.addTempMove(at: index)
	}

	func removeTempMove(at index: Int) {
		objcModel.removeTempMove(at: index)
	}

	func clearTempMoves() {
		objcModel.clearTempMoves()
	}

	func commitTempMoves() {
		objcModel.commitTempMoves()
	}

	func buildReplayEvents(from moveHistory: [(index: Int, player: PlayerObject)]) -> [ReplayEvent] {
		let objcItems = moveHistory.map { MoveHistoryItem(index: $0.index, player: $0.player) }
		return objcModel.buildReplayEvents(objcItems) as? [ReplayEvent] ?? []
	}

	func replaySimple(events: [ReplayEvent]) async {
		await withCheckedContinuation { continuation in
			objcModel.replaySimple(events) {
				continuation.resume()
			}
		}
	}

	func handleDrop(of move: GamePieceObjC, at destinationIndex: Int) {
		objcModel.handleDrop(move.player, sourceIndex: move.sourceIndex, destinationIndex: destinationIndex)
	}

	func prepareTempDrop(of move: GamePieceObjC, at destinationIndex: Int) -> Bool {
		return objcModel.prepareTempDrop(move.player, destinationIndex: destinationIndex)
	}
}
