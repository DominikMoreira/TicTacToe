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
	let activePlayer: PlayerObject
	let inputMode: ObjCInputMode

	var body: some View {
		VStack(spacing: 8) {
			Text("TIC TAC TOE")
				.font(.system(size:40, weight: .bold, design: .rounded))
				.padding(.top)

			// Draggable pieces
			if inputMode == .drag {
				HStack(spacing: 40) {
					VStack {
						Text("X")
							.font(.system(size: 40, weight: .bold, design: .rounded))
							.foregroundColor(.blue)
							.frame(width: 60, height: 60)
							.background(.blue.opacity(0.15))
							.cornerRadius(12)
							.onDrag {
								let pieceToDrag = GamePieceObjC(player: .X, sourceIndex: nil)
								return NSItemProvider(object: pieceToDrag)
							}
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
							.onDrag {
								let pieceToDrag = GamePieceObjC(player: .O, sourceIndex: nil)
								return NSItemProvider(object: pieceToDrag)
							}
							.disabled(activePlayer != .O)
						Text("Drag O")
							.font(.caption)
							.foregroundColor(.secondary)
					}
					scoreView
				}
			} else {
				HStack {
					Spacer()
					scoreView
					Spacer()
				}
			}
		}
		.padding(.horizontal)
	}

	var scoreView: some View {
		VStack(spacing: 12) {
			Text("Score")
				.font(.title2)
				.fontWeight(.semibold)
				.underline()
			HStack(spacing: 20) {
				VStack {
					Text("X")
						.font(.headline)
						.foregroundColor(.blue)
						.underline()
					Text("\(xWins)")
						.font(.title3)
						.fontWeight(.medium)
				}
				.padding()
				.background(Color.blue.opacity(0.1))
				.cornerRadius(12)

				VStack {
					Text("O")
						.font(.headline)
						.foregroundColor(.red)
						.underline()
					Text("\(oWins)")
						.font(.title3)
						.fontWeight(.medium)
				}
				.padding()
				.background(Color.red.opacity(0.1))
				.cornerRadius(12)
			}
		}
		.padding()
		.background(
			RoundedRectangle(cornerRadius: 16)
				.stroke(Color.gray.opacity(0.4), lineWidth: 1)
				.background(Color.white).cornerRadius(16)
		)
	}
}

#Preview {
	HeaderView(xWins:0, oWins:1, activePlayer: .X, inputMode: .drag)
}
