//
//  RemoveEventCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.11.25.
//

#ifndef RemoveEventCPP_hpp
#define RemoveEventCPP_hpp

#include <stdio.h>
#include "ReplayEventCPP.hpp"

class RemoveEventCPP : public ReplayEventCPP {
private:
	int index;

public:
	RemoveEventCPP(int idx);
	int getIndex() const;
};


#endif /* RemoveEventCPP_hpp */
