//
//  ContentView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import SwiftUI
import ConfettiSwiftUI

struct ContentView: View {
	
	@State private var confettiCount: Int = 0
	
	@ObservedObject var TicTac = TicTacModel()
	@ObservedObject var Score = ScoreModel()
	
    var body: some View {
		VStack(spacing: 16) {
			// Header-View
			HeaderView(xWins: Score.xWins, oWins: Score.oWins)
			
			// Board-View
			BoardView(
				labels: (0..<9).map { TicTac.buttonLabel(i: $0)},
				onTap: { i in TicTac.buttonPressed(i: i) }
			)
			.padding()
			
			// Status-View (activePlayer - toggle)
			StatusView(activePlayer: TicTac.activePlayer)
			
			// Restart View
			ControlsView(
				onRestart: {
					TicTac.resetGame()
					Score.resetScores()
				}
			)
        }
		.confettiCannon(trigger: $TicTac.confettiCount)
		.padding(8)
		.frame(minWidth: 480, idealWidth: 520, minHeight: 560)
		.background(Color.white)
		
		// Alert: Spieler hat gewonnen
		.alert("Spieler \(TicTac.activePlayer) hat gewonnen!", isPresented: $TicTac.hasWon) {
			Button("Neustart") {
				Score.addScore(for: TicTac.activePlayer)
				TicTac.resetGame()
			}
		}
		// Alert: Draw
		.alert("Unentschieden", isPresented: $TicTac.isDrawFlag) {
			Button("Neustart") {
				TicTac.resetGame()
			}
		}
    }
}

#Preview {
    ContentView()
}
