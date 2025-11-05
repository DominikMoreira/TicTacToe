//
//  BoardView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct BoardView: View {
	@ObservedObject var TicTac: SwiftTicTacModel_Legacy
	let inputMode: ObjCInputMode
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
//									.foregroundColor(TicTac.colorForCell(i: i))
									.scaleEffect(TicTac.tempBoard[i] != nil && TicTac.board[i] == nil ? 1.2 : 1)
									.animation(.easeInOut(duration: 0.2), value: TicTac.tempBoard[i])
							}
							.aspectRatio(1, contentMode: .fit)

							// Every cell is a destination for the GamePiece
							.onDrop(of: ["com.tictactoe.gamepiece"],
									isTargeted: nil) { providers in
								guard let provider = providers.first else {
									return false
								}
								// let provider unpack item
								provider.loadObject(ofClass: GamePieceObjC.self) { (gamePiece, error) in
									DispatchQueue.main.async {
										if let droppedPiece = gamePiece as? GamePieceObjC {
											TicTac.handleDrop(of: droppedPiece, at: i)
										}
									}
								}
								return true
							}

							// Make Cell draggable when a temporary piece is on it
							.onDrag {
								guard let playerForCell = TicTac.tempBoard[i] else {
									return NSItemProvider()
								}

								let pieceToDrag = GamePieceObjC(player: playerForCell, sourceIndex: NSNumber(value: i))
								print(pieceToDrag)

								return NSItemProvider(object: pieceToDrag)
							}
							// make cell only draggable if a gamepiece is on it
							.disabled(TicTac.tempBoard[i] == nil)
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
