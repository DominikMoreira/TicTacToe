//
//  TempPlaceEventCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.11.25.
//

#ifndef TempPlaceEventCPP_hpp
#define TempPlaceEventCPP_hpp

#include <stdio.h>
#include "ReplayEventCPP.hpp"
#include "SharedEnumsCPP.hpp"

class TempPlaceEventCPP : public ReplayEventCPP {
private:
	int index;
	MyCppEnums::PlayerObject player;

public:
	TempPlaceEventCPP(int idx, MyCppEnums::PlayerObject pl);
	int getIndex() const;
	MyCppEnums::PlayerObject getPlayer() const;
};


#endif /* TempPlaceEventCPP_hpp */
