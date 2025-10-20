//
//  TicTacToeApp.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import SwiftUI

@main
struct TicTacToeApp: App {

	// create models here
	private let scoreModel: ScoreModelObjC
	private let timerModel: TimerModel
	private let ticTacModel: TicTacModel

	// init
	init() {
		let score = ScoreModelObjC()
		let timer = TimerModel()
		let tictac = TicTacModel(scoreModel: score, timerModel: timer)

		self.scoreModel = score
		self.timerModel = timer
		self.ticTacModel = tictac
	}

    var body: some Scene {
        WindowGroup {
            ContentView(
				scoreProvider: scoreModel,
				tictacModel: ticTacModel,
				timerModel: timerModel
			)
        }
    }
}
