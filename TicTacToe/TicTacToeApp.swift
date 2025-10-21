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
	private let timerModel: TimerModelSwiftAdapter
	private let ticTacModel: TicTacModel

	// init
	init() {
		let score = ScoreModelObjC()

		let objcTimer = TimerModelObjC()
		let adapterTimer = TimerModelSwiftAdapter(timerModel: objcTimer)

		let tictac = TicTacModel(scoreModel: score, timerModel: adapterTimer)

		self.scoreModel = score
		self.timerModel = adapterTimer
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
