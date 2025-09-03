//
//  ContentView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 01.09.25.
//

import SwiftUI

struct ContentView: View {
	
	@ObservedObject var TicTac = TicTacModel()
	
    var body: some View {
		VStack(spacing: 16) {
			Text("TIC TAC TOE")
				.font(.system(size: 40, weight: .bold, design: .rounded))
			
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
			
			Text("Spieler \(TicTac.activePlayer) drückt")
				.font(.system(size: 20, design: .rounded))
			
			Button("Restart Game") {
				TicTac.resetGame()
			}
			.buttonStyle(.borderedProminent)
			.tint(.accentColor)
			.controlSize(.large)
        }
		.padding(24)
		.frame(minWidth: 480, idealWidth: 520, minHeight: 560)
		// Alert: Spieler hat gewonnen
		.alert("Spieler \(TicTac.activePlayer) hat gewonnen!", isPresented: $TicTac.hasWon) {
			Button("Neustart") {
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
