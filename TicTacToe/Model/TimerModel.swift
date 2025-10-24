////
////  TimerModel.swift
////  TicTacToe
////
////  Created by Dominik Wunderlich on 08.09.25.
////
//
//import Foundation
//
//// AppKit
//import Combine
//
//class TimerModel: ObservableObject {
//	// Configs
//	let startingSeconds: Int
//	let tick: TimeInterval = 1.0
//	
//	// States for UI
//	@Published var isRunning: Bool = false
//	@Published var current: PlayerObject = .X
//	@Published var xRemaining: Int
//	@Published var oRemaining: Int
//	@Published var isTimeout: Bool = false
//
//	private var timer: Timer?
//	
//	init(startingSeconds: Int = 10) {
//		self.startingSeconds = startingSeconds
//		self.xRemaining = startingSeconds
//		self.oRemaining = startingSeconds
//	}
//	
//	func startTimer(active: PlayerObject = .X) {
//		// Start the match with X
//		guard isRunning == false else {
//			return
//		}
//		
//		current = active
//		armTimer()
//		isRunning = true
//	}
//	
//	func pause() {
//		guard isRunning else { return }
//		timer?.invalidate()
//		timer = nil
//		isRunning = false
//	}
//	
//	func switchPlayer() {
//		if current == .X {
//			current = .O
//		} else {
//			current = .X
//		}
//	}
//	
//	func reset() {
//		xRemaining = startingSeconds
//		oRemaining = startingSeconds
//		current = .X
//	}
//
//	func timeout() {
//		isTimeout = true
//	}
//
//	private func armTimer() {
//		timer = Timer.scheduledTimer(withTimeInterval: tick, repeats: true) { [weak self] _ in
//			guard let self else { return }
//
//			if current == .X {
//				xRemaining = max(0, xRemaining - 1)
//			} else if current == .O {
//				oRemaining = max(0, oRemaining - 1)
//			}
//
//			if xRemaining == 0 || oRemaining == 0 {
//				timeout()
//				pause()
//			}
//		}
//
//		timer?.tolerance = 0.05
//		RunLoop.current.add(timer!, forMode: .common)
//	}
//
//}
