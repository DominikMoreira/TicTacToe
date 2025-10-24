//
//  GameModeSelectionView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 17.09.25.
//

import SwiftUI

struct GameModeSelectionView: View {
	@Binding var selectedMode: ObjCInputMode?
	@Binding var isPresented: Bool

	var body: some View {
		VStack(spacing: 20) {
			Text("Choose a game mode")
				.font(.headline)
				.padding(.top)

			HStack(spacing: 16) {
				Button(action: {
					selectedMode = .tap
					isPresented = false
				}) {
					Text("Tap")
						.frame(maxWidth: .infinity)
				}
				.buttonStyle(.borderedProminent)
				.controlSize(.large)

				Button(action: {
					selectedMode = .drag
					isPresented = false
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
	GameModeSelectionView(
		selectedMode: .constant(nil),
		isPresented: .constant(true)
	)
}
