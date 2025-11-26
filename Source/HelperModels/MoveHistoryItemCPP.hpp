//
//  MoveHistoryItemCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 19.11.25.
//

#ifndef MoveHistoryItemCPP_hpp
#define MoveHistoryItemCPP_hpp

#include <stdio.h>
#include "SharedEnumsCPP.hpp"

class MoveHistoryItemCpp {
private:
	int index;
	MyCppEnums::PlayerObject player;

public:
	// init
	MoveHistoryItemCpp(int index, MyCppEnums::PlayerObject player);

	int getIndex() const;
	MyCppEnums::PlayerObject getPlayer() const;

	void setIndex(int index);
	void setPlayer(MyCppEnums::PlayerObject player);
};

#endif /* MoveHistoryItemCPP_hpp */
