//
//  SharedEnumsCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 14.11.25.
//

#include "SharedEnumsCPP.hpp"
#include <iostream>

namespace MyCppEnums {

#pragma mark - PlayerObject
PlayerObject convertToCppPlayerObject(int objCPlayer) {
	switch(objCPlayer) {
		case 0:
			return PlayerObject::X;
		case 1:
			return PlayerObject::O;
		default:
			return PlayerObject::X;
	}
}

int convertFromCppPlayerObject(PlayerObject cppPlayer) {
	switch(cppPlayer) {
		case PlayerObject::X:
			return 0;
		case PlayerObject::O:
			return 1;
	}
	return 0;
}

// Debug Methode für C++ Check
void printPlayerObject(PlayerObject player) {
	switch (player) {
		case PlayerObject::X:
			std::cout << "Debug from C++ : PlayerObject is X" << std::endl;
			break;
		case PlayerObject::O:
			std::cout << "DEBUG from C++ : PlayerObject is O" << std::endl;
			break;
	}
}

#pragma mark - InputMode
InputMode convertToCppInputMode(int objcInputMode) {
	switch(objcInputMode) {
		case 0:
			return InputMode::Tap;
		case 1:
			return InputMode::Drag;
		default:
			return InputMode::Tap;
	}
}

int convertFromCppInputMode(InputMode cppInputMode) {
	switch(cppInputMode) {
		case InputMode::Tap:
			return 0;
		case InputMode::Drag:
			return 1;
	}
	return 0;
}

#pragma mark - GameAlertType
GameAlertType convertToCppGameAlertType(int objCType) {
	switch(objCType) {
		case 0:
			return GameAlertType::PlayerWon;
		case 1:
			return GameAlertType::Draw;
		case 2:
			return GameAlertType::Timeout;
		default:
			return GameAlertType::Draw;
	}
}

int convertFromCppGameAlertType(GameAlertType cppType) {
	switch (cppType) {
		case GameAlertType::PlayerWon:
			return 0;
		case GameAlertType::Draw:
			return 1;
		case GameAlertType::Timeout:
			return 2;
	}
	return 1;
}

void printGameAlertType(GameAlertType type) {
	switch (type) {
		case GameAlertType::PlayerWon:
			std::cout << "Debug C++ GameAlertType: PlayerWon" << std::endl; break;
		case GameAlertType::Draw:
			std::cout << "Debug C++ GameAlertType: Draw" << std::endl; break;
		case GameAlertType::Timeout:
			std::cout << "Debug C++ GameAlertType: Timeout" << std::endl; break;
	}
}

std::string getGameAlertTitle(GameAlertType type, PlayerObject* player) {
	switch (type) {
		case GameAlertType::PlayerWon:
			if (player) {
				std::string playerStr = (*player == PlayerObject::X) ? "X" : "O";
				return "Spieler " + playerStr + " hat gewonnen!";
			} else {
				return "Spieler hat gewonnen!";
			}
		case GameAlertType::Draw:
			return "Unentschieden";
		case GameAlertType::Timeout:
			return "Timeout - Zeit abgelaufen";
	}
}


}
