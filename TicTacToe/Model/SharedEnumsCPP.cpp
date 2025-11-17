//
//  SharedEnumsCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 14.11.25.
//

#include "SharedEnumsCPP.hpp"
#include <iostream>

namespace MyCppEnums {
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
