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

	private let scoreModel: ScoreModelObjC
	private let timerModel: TimerModelSwiftAdapter
	private let ticTacModel: SwiftTicTacModel_Legacy
	private let objcTimerModel: TimerModelObjC

//	private var mainViewController: MainViewController!
//	private var modeSelectionViewController: ModeSelectionViewController!

	override init() {
		let score = ScoreModelObjC()

		let objcTimer = TimerModelObjC()
		let adapterTimer = TimerModelSwiftAdapter(timerModel: objcTimer)

		let ticTac = SwiftTicTacModel_Legacy(scoreModel: score, timerModel: objcTimer)

		self.scoreModel = score
		self.objcTimerModel = objcTimer
		self.timerModel = adapterTimer
		self.ticTacModel = ticTac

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
			tictacModel: self.ticTacModel,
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

