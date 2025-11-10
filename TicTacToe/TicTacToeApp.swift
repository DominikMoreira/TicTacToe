//
//  TicTacToeApp.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//
import SwiftUI

@main
struct TicTacToeApp: App {
	private let scoreModel = ScoreModelObjC()
	private let timerModel = TimerModelObjC()

	@StateObject private var viewModel: TicTacViewModel

	init() {
		let objcLogic = TicTacModel(scoreModel: scoreModel, timerModel: timerModel)

		_viewModel = StateObject(wrappedValue: TicTacViewModel(gameLogic: objcLogic))
	}

	var body: some Scene {
		WindowGroup {
			ContentView()
				.environmentObject(viewModel)
		}
	}
}
