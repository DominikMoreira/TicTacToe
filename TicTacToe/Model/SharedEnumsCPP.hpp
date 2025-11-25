//
//  SharedEnumsCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 14.11.25.
//

#ifndef SharedEnumsCPP_hpp
#define SharedEnumsCPP_hpp

#include <stdio.h>
#include <string>

namespace MyCppEnums {
#pragma mark - PlayerObject
enum PlayerObject {
	X = 0,
	O = 1,
	None = 2
};

PlayerObject convertToCppPlayerObject(int objCPlayer);
int convertFromCppPlayerObject(PlayerObject cppPlayer);

void printPlayerObject(PlayerObject player);

#pragma mark - InputMode
enum InputMode {
	Default,
	Tap,
	Drag
};
InputMode convertToCppInputMode(int objcInputMode);
int convertFromCppInputMode(InputMode cppInputMode);

#pragma mark - GameAlertType
enum GameAlertType {
	PlayerWon,
	Draw,
	Timeout
};

GameAlertType convertToCppGameAlertType(int objcType);
int convertFromCppGameAlertType(GameAlertType cppType);
std::string getGameAlertTitle(GameAlertType type, PlayerObject* player = nullptr);
void printGameAlertType(GameAlertType type);

}

#endif /* SharedEnumsCPP_hpp */
