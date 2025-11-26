//
//  ScoreModelCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 17.11.25.
//

#include "ScoreModelCPP.hpp"

ScoreModelCpp::ScoreModelCpp() : xWins(0), oWins(0) {}

void ScoreModelCpp::addScore(MyCppEnums::PlayerObject player) {
	switch(player) {
		case MyCppEnums::PlayerObject::X: xWins++; break;
		case MyCppEnums::PlayerObject::O: oWins++; break;
	}
}

void ScoreModelCpp::resetScores() {
	xWins = 0;
	oWins = 0;
}

int ScoreModelCpp::getXWins() const {
	return xWins;
}

int ScoreModelCpp::getOWins() const {
	return oWins;
}
