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
	
    var body: some View {
		VStack(spacing: 8) {
			Text("TIC TAC TOE")
				.font(.system(size:40, weight: .bold, design: .rounded))
			Text("Score \(xWins) X:\(oWins) O")
		}
    }
}

#Preview {
	HeaderView(xWins:0, oWins:1)
}
