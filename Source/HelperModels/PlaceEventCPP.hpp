//
//  PlaceEventCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.11.25.
//

#ifndef PlaceEventCPP_hpp
#define PlaceEventCPP_hpp

#include <stdio.h>
#include "ReplayEventCPP.hpp"
#include "SharedEnumsCPP.hpp"

class PlaceEventCPP : public ReplayEventCPP {
private:
	int index;
	MyCppEnums::PlayerObject player;

public:
	PlaceEventCPP(int idx, MyCppEnums::PlayerObject pl);
	int getIndex() const;
	MyCppEnums::PlayerObject getPlayer() const;
};

#endif /* PlaceEventCPP_hpp */
