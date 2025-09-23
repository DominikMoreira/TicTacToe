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


	func applicationDidFinishLaunching(_ aNotification: Notification) {
			// 1. Erstelle eine Instanz unseres ViewControllers aus der XIB-Datei.
			mainViewController = MainViewController()

			// 2. Erstelle das Hauptfenster der App.
			window = NSWindow(
				contentRect: NSRect(x: 0, y: 0, width: 480, height: 300),
				styleMask: [.titled, .closable, .miniaturizable, .resizable],
				backing: .buffered,
				defer: false)

			// 3. Setze den Inhalt des Fensters auf die Ansicht deines Controllers.
			window.contentView = mainViewController.view

			window.center() // Zentriert das Fenster auf dem Bildschirm.
			window.title = "Tic Tac Toe AppKit App"
			window.makeKeyAndOrderFront(nil) // Zeigt das Fenster an.
	}

	func applicationWillTerminate(_ aNotification: Notification) {
		// Insert code here to tear down your application
	}

	func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
		return true
	}


}

