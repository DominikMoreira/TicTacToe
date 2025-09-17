//
//  HeaderView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct HeaderView: View {
	let xWins: Int
	let oWins: Int
	let activePlayer: Player
	
    var body: some View {
		VStack(spacing: 8) {
			Text("TIC TAC TOE")
				.font(.system(size:40, weight: .bold, design: .rounded))
			Text("Score \(xWins) X:\(oWins) O")
			
			// Draggable pieces
			HStack(spacing: 40) {
				VStack {
					Text("X")
						.font(.system(size: 40, weight: .bold, design: .rounded))
						.foregroundColor(.blue)
						.frame(width: 60, height: 60)
						.background(.blue.opacity(0.15))
						.cornerRadius(12)
						.draggable(GamePiece(player: .X, sourceIndex: nil))
						.disabled(activePlayer != .X)
					Text("Drag X")
						.font(.caption)
						.foregroundColor(.secondary)
				}
				
				VStack {
					Text("O")
						.font(.system(size: 40, weight: .bold, design: .rounded))
						.foregroundColor(.red)
						.frame(width: 60, height: 60)
						.background(.red.opacity(0.15))
						.cornerRadius(12)
						.draggable(GamePiece(player: .O, sourceIndex: nil))
						.disabled(activePlayer != .O)
					Text("Drag O")
						.font(.caption)
						.foregroundColor(.secondary)
				}
			}
		}
    }
}

#Preview {
	HeaderView(xWins:0, oWins:1, activePlayer: .X)
}
