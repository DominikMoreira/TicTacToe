//
//  BoardView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct BoardView: View {
	@ObservedObject var TicTac: TicTacModel
	let inputMode: InputMode
	let onTap: (Int) -> Void

	private let spacing: CGFloat = 0
	private var columns: [GridItem] {
		Array(repeating: GridItem(.flexible(), spacing: spacing, alignment: .center), count: 3)
	}

    var body: some View {
		GeometryReader { geo in
			let side = min(geo.size.width, geo.size.height)
			
			ZStack {
				// Black background board for the whole board
				RoundedRectangle(cornerRadius: 16)
					.fill(Color.black)
					
				// 3x3 white Buttons Grid on top
				LazyVGrid(columns: columns, spacing: spacing) {
					ForEach(0..<9, id: \.self) { i in
						Button {
							if inputMode == .tap {
								onTap(i)
							} else if inputMode == .drag {
								if TicTac.tempBoard[i] == nil && TicTac.board[i] == nil {
									TicTac.removeTempMove(at: i)
								}
							}
						} label: {
							ZStack {
								RoundedRectangle(cornerRadius: 6)
									.fill(Color.white)
								Text(TicTac.buttonLabel(i: i))
									.font(.system(size: side / 6, weight: .bold, design: .rounded))
									.foregroundColor(TicTac.colorForCell(i: i))
									.scaleEffect(TicTac.tempBoard[i] != nil && TicTac.board[i] == nil ? 1.2 : 1)
									.animation(.easeInOut(duration: 0.2), value: TicTac.tempBoard[i])
							}
							.aspectRatio(1, contentMode: .fit)

							// Give drop direct to the Tic-Tac model
							.dropDestination(for: String.self) { items, location in
								guard inputMode == .drag else { return false }
								if items.isEmpty {
									return false
								}
								let value =  items[0]
								
								return handleDrop(value, at: i)
							}
						}
						.buttonStyle(.plain)
						.draggable(TicTac.buttonLabel(i: i)) {
							Text(TicTac.buttonLabel(i: i))
								.font(.system(size: 30, weight: .bold))
								.foregroundColor(TicTac.colorForCell(i: i))
						}
					}
				}
				.frame(width: side, height: side)

				GridLines()
					.allowsHitTesting(false)
			}
			.frame(width: side, height: side)
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

		}
    }
	private func handleDrop(_ value: String, at index: Int) -> Bool {
		guard inputMode == .drag else { return false }

		// 1. allow only "X" or "O"
		let isValidPiece = (value == "X" || value == "O")
		if !isValidPiece { return false }

		let gameIsActive = (TicTac.winner == nil)
		guard gameIsActive else { return false }

		// 2. check if players turn
		let isCurrentPlayersPiece = (value == "X" && TicTac.activePlayer == .X) ||
									(value == "O" && TicTac.activePlayer == .O)

		guard isCurrentPlayersPiece else { return false }

		// 3. check status of cell
		let cellHasCommittedPiece = (TicTac.board[index] != nil)
		if cellHasCommittedPiece { return false }

		// 4. Store the temporary move
		let cellHasTempPiece = (TicTac.tempBoard[index] != nil)

		if cellHasTempPiece {
			TicTac.removeTempMove(at: index)
		} else {
			TicTac.addTempMove(at: index)
		}
		return true
	}
}


//Draws the two vertical and two horizontal lines of the classic board.
// Scales line thickness with board size so it looks right on any device.
private struct GridLines: View {
	var body: some View {
		GeometryReader { g in
			let w = g.size.width
			let t = max(2, w * 0.035)  // ~3.5% of width; increase for thicker lines

			ZStack {
				// Vertical grid lines
				HStack(spacing: 0) {
					Spacer()
					Rectangle().frame(width: t)   // between column 1 and 2
					Spacer()
					Rectangle().frame(width: t)   // between column 2 and 3
					Spacer()
				}

				// Horizontal grid lines
				VStack(spacing: 0) {
					Spacer()
					Rectangle().frame(height: t)  // between row 1 and 2
					Spacer()
					Rectangle().frame(height: t)  // between row 2 and 3
					Spacer()
				}
			}
			.foregroundColor(.black)
		}
	}
}


//
//#Preview {
//	BoardView()
//}
