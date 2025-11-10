//
//  GameModeSelectionView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 17.09.25.
//

import SwiftUI

struct GameModeSelectionView: View {
	var onSelect: (ObjCInputMode) -> Void

	var body: some View {
		VStack(spacing: 20) {
			Text("Choose a game mode")
				.font(.headline)
				.padding(.top)

			HStack(spacing: 16) {
				Button(action: {
					onSelect(.tap)
				}) {
					Text("Tap")
						.frame(maxWidth: .infinity)
				}
				.buttonStyle(.borderedProminent)
				.controlSize(.large)

				Button(action: {
					onSelect(.drag)
				}) {
					Text("Drag & Drop")
						.frame(maxWidth: .infinity)
				}
				.buttonStyle(.borderedProminent)
				.controlSize(.large)
			}
			.padding(.horizontal)
		}
		.padding()
	}
}

#Preview {
	GameModeSelectionView(onSelect: { selectedMode in
		print("Mode selected: \(selectedMode)")
	})
}
