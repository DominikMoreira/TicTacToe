//
//  TimerView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 08.09.25.
//

import SwiftUI

struct TimerView: View {
	@ObservedObject var clock: TimerModelSwiftAdapter

	private func toMinuteSecond(_ s: Int) -> String {
		let minutes = s / 60
		let seconds = s % 60
		return "\(minutes):\(seconds < 10 ? "0" : "")\(seconds)"
	}

	var body: some View {
		HStack(spacing: 24) {
			VStack {
				Text("X")
					.font(.system(size: 28, weight: .bold))
				Text(toMinuteSecond(clock.xRemaining))
					.font(.system(size: 28, weight: .bold, design: .monospaced))
					.foregroundStyle(clock.current == .X && clock.isRunning ? .green : .primary)
			}
			VStack {
				Text("O")
					.font(.system(size: 28, weight: .bold))
				Text(toMinuteSecond(clock.oRemaining))
					.font(.system(size: 28, weight: .bold, design: .monospaced))
					.foregroundStyle(clock.current == .O && clock.isRunning ? .green : .primary)
			}
		}
	}
}

//#Preview {
//	TimerView(clock: .init(startingSeconds: 10))
//}
