//
//  StatusView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct StatusView: View {
	let activePlayer: Player
	
    var body: some View {
        Text("Spieler \(activePlayer) ist dran")
			.font(.system(size: 24, design: .rounded))
    }
}
