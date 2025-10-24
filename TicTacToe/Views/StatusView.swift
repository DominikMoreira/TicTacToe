//
//  StatusView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct StatusView: View {
	let activePlayer: PlayerObject
	
	var body: some View {
		Text("Player \(activePlayer) turn")
			.font(.system(size: 24, design: .rounded))
			.foregroundColor(activePlayer == .X ? .blue : .red)
			.padding()
			.frame(maxWidth: .infinity)
			.background(
				RoundedRectangle(cornerRadius: 16)
					.fill(Color(activePlayer == .X ? Color.blue : Color.red)).opacity(0.1)
					.overlay(content: {
						RoundedRectangle(cornerRadius: 16)
							.stroke(activePlayer == .X ? Color.blue : Color.red, lineWidth: 2)
					})
			)
			.shadow(color: .black.opacity(0.1), radius: 4, x: 0, y: 2)
			.padding(.horizontal)
	}
}

#Preview {
	StatusView(activePlayer: .X)
}
