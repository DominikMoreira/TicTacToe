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
			// Titel
			Text("TIC TAC TOE")
				.font(.system(size: 40, weight: .bold, design: .rounded))
			
			// Spielstand
			Text("Score \(Score.xWins) X : \(Score.oWins) O")
			
			let col = Array(repeating: GridItem(.flexible(), spacing: 8, alignment: .center), count: 3)
			
			LazyVGrid(columns: col, spacing: 8, content: {
				ForEach(0..<9) { i in
					Button(action: {
						TicTac.buttonPressed(i: i)
					}, label: {
						Text(TicTac.buttonLabel(i: i))
							.frame(width: 100, height: 100)
							.background(.blue)
							.font(.system(size: 40, weight: .heavy, design: .rounded))
							.foregroundStyle(.white)
					})
					.buttonStyle(.plain)

				}
			})
			.padding()
			
			// Spieler der am Zug ist.
			Text("Spieler \(TicTac.activePlayer) drückt")
				.font(.system(size: 20, design: .rounded))
			
			// Restart button
			Button("Restart Game") {
				TicTac.resetGame()
				Score.resetScores()
			}
			.buttonStyle(.borderedProminent)
			.tint(.accentColor)
			.controlSize(.large)
        }
		.confettiCannon(trigger: $TicTac.confettiCount)
		.padding(24)
		.frame(minWidth: 480, idealWidth: 520, minHeight: 560)
		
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
