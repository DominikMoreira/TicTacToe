//
//  SharedEnumsCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 14.11.25.
//

#include "SharedEnumsCPP.hpp"
#include <iostream>

namespace MyCppEnums {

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
}
