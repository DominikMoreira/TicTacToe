//
//  SharedEnumsCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 14.11.25.
//

#ifndef SharedEnumsCPP_hpp
#define SharedEnumsCPP_hpp

#include <stdio.h>

namespace MyCppEnums {
#pragma mark - PlayerObject
enum PlayerObject {
	X,
	O
};

PlayerObject convertToCppPlayerObject(int objCPlayer);
int convertFromCppPlayerObject(PlayerObject cppPlayer);

void printPlayerObject(PlayerObject player);
}

#pragma mark - InputMode
enum InputMode {
	Tap,
	Drag
};
InputMode convertToCppInputMode(int objcInputMode);
int convertFromCppInputMode(InputMode cppInputMode);

#endif /* SharedEnumsCPP_hpp */
