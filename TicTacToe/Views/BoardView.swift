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
	
	private let columns = Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .center), count: 3)
	
    var body: some View {
		ZStack {
			// Buttons Grid
			LazyVGrid(columns: columns) {
				ForEach(labels.indices, id: \.self) { i in
					Button {
						onTap(i)
					} label: {
						Text(labels[i])
							.frame(width: 100, height: 100)
							.background(.blue)
							.font(.system(size: 40, weight: .heavy, design: .rounded))
							.foregroundStyle(.white)
					}
					.buttonStyle(.plain)
				}
			}
			
			// Lines overlay
			GeometryReader { geo in
				let width = geo.size.width
				let height = geo.size.height
				let lineThickness: CGFloat = 8
				let lineColor: Color = .white
				
				// vertical lines
				Rectangle()
					.fill(lineColor)
					.frame(width: lineThickness, height: height)
					.position(x: width / 3, y: height / 2)
				
				Rectangle()
					.fill(lineColor)
					.frame(width: lineThickness, height: height)
					.position(x: 2 * width / 3, y: height / 2)
				
				// horizontal lines
				Rectangle()
					.fill(lineColor)
					.frame(width: width, height: lineThickness)
					.position(x: width / 2, y: height / 3)
				
				Rectangle()
					.fill(lineColor)
					.frame(width: width, height: lineThickness)
					.position(x: width / 2, y: 2 * height / 3)
			}
		}
    }
}
