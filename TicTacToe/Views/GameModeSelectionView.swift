//
//  GameModeSelectionView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 17.09.25.
//

import SwiftUI

struct GameModeSelectionView: View {
	@Binding var selectedMode: InputMode?
	@Binding var isPresented: Bool

	var body: some View {
		VStack {
			Text("Choose a game mode")

			Button("Tap") {
				selectedMode = .tap
				isPresented = false
			}
			.padding()

			Button("Drag & Drop") {
				selectedMode = .drag
				isPresented = false
			}
			.padding()
		}
	}
}

#Preview {
	GameModeSelectionView(
		selectedMode: .constant(nil),
		isPresented: .constant(true)
	)
}
