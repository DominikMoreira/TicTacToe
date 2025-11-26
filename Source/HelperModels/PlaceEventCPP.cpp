//
//  PlaceEventCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.11.25.
//

#include "PlaceEventCPP.hpp"

PlaceEventCPP::PlaceEventCPP(int idx, MyCppEnums::PlayerObject pl) : index(idx), player(pl) {}

int PlaceEventCPP::getIndex() const { return index; }
MyCppEnums::PlayerObject PlaceEventCPP::getPlayer() const { return player; }
