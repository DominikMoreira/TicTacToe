//
//  BoardView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct BoardView: View {
	@ObservedObject var TicTac: TicTacModel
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
						Button { onTap(i) } label: {
							ZStack {
								RoundedRectangle(cornerRadius: 6).fill(Color.white)

								Text(TicTac.buttonLabel(i: i))
									.font(.system(size: side / 6, weight: .bold, design: .rounded))
									.foregroundColor(TicTac.colorForCell(i: i))
							}
							.aspectRatio(1, contentMode: .fit)

							// Give drop direct to the Tic-Tac model
							.dropDestination(for: String.self) { items, location in
								if items.isEmpty {
									return false
								}
								let value =  items[0]
								
								return handleDrop(value, at: i)
							}
						}
						.buttonStyle(.plain)
					}
				}
				.frame(width: side, height: side)
				
				GridLines()
					.allowsHitTesting(false)
			}
			.frame(width: side, height: side)
			.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

		}
		Button("Submit Move") {
			if let index = TicTac.pendingMoveIndex {
				TicTac.buttonPressed(i: index)
				TicTac.pendingMoveIndex = nil
			}
		}
		.disabled(TicTac.pendingMoveIndex == nil)
    }
	private func handleDrop(_ value: String, at index: Int) -> Bool {
		// 1. allow only "X" or "O"
		let isValidPiece = (value == "X" || value == "O")
		if !isValidPiece { return false }
		
		// 2. only if cell is Empty
		let cellIsEmpty = TicTac.buttonLabel(i: index).isEmpty
		let gameIsActive = (TicTac.winner == nil)
		if !cellIsEmpty || !gameIsActive { return false }
		
		// 3. Only the activePlayer is allowed to drop its figure
		let isXsTurn = (TicTac.activePlayer == .X)
		let isOsTurn = (TicTac.activePlayer == .O)
		
		if value == "X" && !isXsTurn { return false }
		if value == "O" && !isOsTurn { return false }
		
		// 4. Store the pending move
		TicTac.pendingMoveIndex = index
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
