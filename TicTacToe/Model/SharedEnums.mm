//
//  SharedEnums.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 18.11.25.
//

#import "SharedEnums.h"
#import "SharedEnumsCPP.hpp"

#pragma mark - PlayerObject
MyCppEnums::PlayerObject convertToCppPlayerObject(int objCPlayer) {
	return MyCppEnums::convertToCppPlayerObject(objCPlayer);
}

int convertFromCppPlayerObject(MyCppEnums::PlayerObject cppPlayer) {
	return MyCppEnums::convertFromCppPlayerObject(cppPlayer);
}

#pragma mark - InputMode

#pragma mark - GameAlertType
MyCppEnums::GameAlertType convertToCppGameAlertType(int objCType) {
	return MyCppEnums::convertToCppGameAlertType(objCType);
}

int convertFromCppGameAlertType(MyCppEnums::GameAlertType cppType) {
	return MyCppEnums::convertFromCppGameAlertType(cppType);
}

