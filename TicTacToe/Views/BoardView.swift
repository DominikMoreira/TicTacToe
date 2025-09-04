//
//  BoardView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct BoardView: View {
	let labels: [String]
	let onTap: (Int) -> Void // -- check what does this mean
	
	private let columns = Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .center), count: 3)
	
    var body: some View {
		LazyVGrid(columns: columns, spacing: 8) {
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
    }
}
