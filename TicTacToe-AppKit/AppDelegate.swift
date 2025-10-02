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

	private var mainViewController: MainViewController!
	private var modeSelectionViewController: ModeSelectionViewController!
	private var dragAndDropViewController: DragAndDropViewController!

	func applicationDidFinishLaunching(_ aNotification: Notification) {
		showModeSelection()
	}

	private func showModeSelection() {
		modeSelectionViewController = ModeSelectionViewController()
		modeSelectionViewController.delegate = self
		window.contentViewController = modeSelectionViewController
		window.title = "Choose Mode"
	}

	private func showMainGame(selectedMode: String) {
		print("Starting game with mode: \(selectedMode)")
		if selectedMode == "tap" {
			mainViewController = MainViewController()

			window.contentViewController = mainViewController
			window.title = "Tic Tac Toe - Tap"
		} else {
			dragAndDropViewController = DragAndDropViewController()
			window.contentViewController = dragAndDropViewController
			window.title = "Tic Tac Toe - Drag and Drop"
		}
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

