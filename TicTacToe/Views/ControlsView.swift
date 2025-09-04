//
//  ControlsView.swift
//  TicTacToe
//
//  Created by Dominik Wunderlich on 04.09.25.
//

import SwiftUI

struct ControlsView: View {
	let onRestart: () -> Void
	
    var body: some View {
		Button("Restart Game", action: onRestart)
			.buttonStyle(.borderedProminent)
			.tint(.accentColor)
			.controlSize(.large)
    }
}
