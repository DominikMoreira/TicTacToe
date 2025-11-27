//
//  BoardView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct BoardView: View {
	@EnvironmentObject var viewModel: TicTacViewModel

	let inputMode: ObjCInputMode
	let onTap: (Int) -> Void

	private let spacing: CGFloat = 0
	private var columns: [GridItem] {
		Array(repeating: GridItem(.flexible(), spacing: spacing, alignment: .center), count: 3)
	}

	private func playerObject(from any: Any?) -> PlayerObject? {
		if let num = any as? NSNumber {
			return PlayerObject(rawValue: num.intValue)
		}
		return nil
	}

	var body: some View {
		let gameLogic = viewModel.gameLogic

		GeometryReader { geo in
			let side = min(geo.size.width, geo.size.height)
			let corner: CGFloat = 16
			let borderThickness = max(2, side * 0.035)

			ZStack {
				// Board background and outer border
				RoundedRectangle(cornerRadius: corner)
					.fill(Color.white)
				RoundedRectangle(cornerRadius: corner)
					.stroke(Color.black, lineWidth: borderThickness)

				// Cells
				LazyVGrid(columns: columns, spacing: spacing) {
					ForEach(0..<9, id: \.self) { i in
						BoardCellView(
							index: i,
							tempPlayer: playerObject(from: gameLogic.tempBoard[i]),
							boardPlayer: playerObject(from: gameLogic.board[i]),
							inputMode: self.inputMode,
							side: side,
							onTap: self.onTap,
							onDrop: { gamePiece, destinationIndex in
								DispatchQueue.main.async {
									gameLogic.handleDrop(gamePiece.player, sourceIndex: gamePiece.sourceIndex, destinationIndex: destinationIndex)
								}
							},
							onRemoveTempMove: { index in
								gameLogic.removeTempMove(at: index)
							},
							onDrag: { index, player in
								let pieceToDrag = GamePieceObjC(player: player, sourceIndex: NSNumber(value: index))
								return NSItemProvider(object: pieceToDrag)
							}
						)
					}
				}

				// Classic tic-tac-toe grid lines
				GridLines()
			}
			.clipShape(RoundedRectangle(cornerRadius: corner))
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

private struct BoardCellView: View {
	let index: Int
	let tempPlayer: PlayerObject?
	let boardPlayer: PlayerObject?
	let inputMode: ObjCInputMode
	let side: CGFloat

	let onTap: (Int) -> Void
	let onDrop: (GamePieceObjC, Int) -> Void
	let onRemoveTempMove: (Int) -> Void
	let onDrag: (Int, PlayerObject) -> NSItemProvider

	// Returns the display symbol for this cell:
	private func symbolForCell() -> String {
		if let player = boardPlayer {
			return player == .X ? "X" : "O"
		}
		if let player = tempPlayer {
			return player == .X ? "X" : "O"
		}
		return ""
	}

	// Returns the color for this cell's symbol:
	private func colorForCell() -> Color {
		if let player = boardPlayer {
			return player == .X ? .blue : .red
		}
		if let player = tempPlayer {
			return player == .X ? .blue : .red
		}
		return .primary
	}

	var body: some View {
		Button(action: {
			// Button-Logik ist jetzt hier gekapselt
			if inputMode == .tap {
				onTap(index)
			} else if inputMode == .drag {
				if tempPlayer == nil && boardPlayer == nil {
					onRemoveTempMove(index)
				}
			}
		}) {
			// Optik
			ZStack {
				RoundedRectangle(cornerRadius: 6).fill(Color.white)
				Text(symbolForCell())
					.font(.system(size: side / 6, weight: .bold, design: .rounded))
					.foregroundColor(colorForCell())
					.scaleEffect(tempPlayer != nil && boardPlayer == nil ? 1.2 : 1)
					.animation(.easeInOut(duration: 0.2), value: tempPlayer)
			}
			.aspectRatio(1, contentMode: .fit)
		}
		.buttonStyle(.plain)
		.onDrop(of: ["com.tictactoe.gamepiece"], isTargeted: nil) { providers in
			guard let provider = providers.first else { return false }
			provider.loadObject(ofClass: GamePieceObjC.self) { (gamePiece, error) in
				if let droppedPiece = gamePiece as? GamePieceObjC {
					onDrop(droppedPiece, index)
				}
			}
			return true
		}
		.onDrag {
			guard let player = tempPlayer else { return NSItemProvider() }
			return onDrag(index, player)
		}
		// Only disable the button in drag mode when there's nothing to drag.
		.disabled(inputMode == .drag && tempPlayer == nil)
	}
}

//
//#Preview {
//	BoardView()
//}
