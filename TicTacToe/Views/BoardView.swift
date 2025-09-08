//
//  BoardView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct BoardView: View {
	let labels: [String]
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
					ForEach(labels.indices, id: \.self) { i in
						Button {
							onTap(i)
						} label: {
							ZStack {
								// Cell-background
								RoundedRectangle(cornerRadius: 6)
									.fill(Color.white)
								
								// Content of the cell: "X", "O" or empty
								Text(labels[i])
									.font(.system(size: side / 6, weight: .bold, design: .rounded))
									.foregroundColor(.black)
							}
							.aspectRatio(1, contentMode: .fit) // fix: force cell to be a square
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
