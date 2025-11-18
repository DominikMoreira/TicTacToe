//
//  AppDelegate.swift
//  TicTacToe-AppKit
//
//  Created by Dominik Wunderlich on 22.09.25.
//

import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {

	@IBOutlet var window: NSWindow!

	private let scoreModel: ScoreDataProtocol
	private let timerModel: TimerModelSwiftAdapter
	private let objcTicTacModel: NSObject & TicTacModelProtocol
	private let objcTimerModel: TimerModelProtocol

	override init() {
	 let score = ScoreModelObjC()
	 let objcTimer = TimerModelObjC()

	 let mainLogic = TicTacModel(scoreModel: score, timerModel: objcTimer)

	 let adapterTimer = TimerModelSwiftAdapter(timerModel: objcTimer)

	 // Forward the timer delegate callback to the Objective-C game model
	 adapterTimer.forwardTarget = mainLogic

	 self.scoreModel = score
	 self.objcTimerModel = objcTimer
	 self.objcTicTacModel = mainLogic
	 self.timerModel = adapterTimer

	 super.init()
 }

	func applicationDidFinishLaunching(_ aNotification: Notification) {
		showModeSelection()
	}

	private func showModeSelection() {
		let modeSelectionViewController = ModeSelectionViewController()
		modeSelectionViewController.delegate = self
		window.contentViewController = modeSelectionViewController
		window.title = "Choose Mode"
	}


	private func showMainGame(selectedMode: String) {
	 let mainViewController = MainViewController(
		 tictacModel: self.objcTicTacModel,
		 scoreModel: self.scoreModel,
		 timerModel: self.timerModel
	 )
	 mainViewController.delegate = self

	 window.contentViewController = mainViewController
	 window.title = "Tic Tac Toe"

	 mainViewController.setupBoard(for: selectedMode)
 }

	func applicationWillTerminate(_ aNotification: Notification) {
		// Insert code here to tear down your application
	}

	func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
		return true
	}
}

extension AppDelegate: ModeSelectionDelegate {
	func didSelectMode(mode: String) {
		showMainGame(selectedMode: mode)
	}
}

extension AppDelegate: MainViewControllerDelegate {
	func didRequestModeSelection() {
		showModeSelection()
	}
}

