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
enum PlayerObject {
	X,
	O
};

void printPlayerObject(PlayerObject player);
}

#endif /* SharedEnumsCPP_hpp */
