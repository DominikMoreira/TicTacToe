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
		guard let contentView = window.contentView else {
			return
		}
		mainViewController = MainViewController()
		mainViewController.view.frame = contentView.bounds
		mainViewController.view.translatesAutoresizingMaskIntoConstraints = false

		contentView.addSubview(mainViewController.view)
		mainViewController.view.centerXAnchor.constraint(equalTo: contentView.centerXAnchor).isActive = true
		mainViewController.view.centerYAnchor.constraint(equalTo: contentView.centerYAnchor).isActive = true
		mainViewController.view.leadingAnchor.constraint(equalTo: contentView.leadingAnchor).isActive = true
		mainViewController.view.trailingAnchor.constraint(equalTo: contentView.trailingAnchor).isActive = true
		mainViewController.view.topAnchor.constraint(equalTo: contentView.topAnchor).isActive = true
		mainViewController.view.bottomAnchor.constraint(equalTo: contentView.bottomAnchor).isActive = true

		Bundle.main.loadNibNamed("Empty", owner: self, topLevelObjects: nil)

	}

	func applicationWillTerminate(_ aNotification: Notification) {
		// Insert code here to tear down your application
	}

	func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
		return true
	}


}

