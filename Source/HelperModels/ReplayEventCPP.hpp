//
//  ReplayEventCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.11.25.
//

#ifndef ReplayEventCPP_hpp
#define ReplayEventCPP_hpp

#include <stdio.h>

/**
Base-Class used for all Replay-Events (TempPlaceEvent, RemoveEvent and PlaceEvent).

 This class should never be instantiated, it just fungates as a parent class for the above mentioned.

 Since the ReplayEvent itself does have no logic, it does not have a cpp file.
 */

class ReplayEventCPP {
	public: ReplayEventCPP() = default;
	virtual ~ReplayEventCPP() {}
};

#endif /* ReplayEventCPP_hpp */
