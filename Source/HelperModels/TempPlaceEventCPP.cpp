//
//  TempPlaceEventCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.11.25.
//

#include "TempPlaceEventCPP.hpp"

TempPlaceEventCPP::TempPlaceEventCPP(int idx, MyCppEnums::PlayerObject pl) : index(idx), player(pl) {}

int TempPlaceEventCPP::getIndex() const { return index; }
MyCppEnums::PlayerObject TempPlaceEventCPP::getPlayer() const { return player; }
