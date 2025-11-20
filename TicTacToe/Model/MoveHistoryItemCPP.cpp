//
//  MoveHistoryItemCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 19.11.25.
//

#include "MoveHistoryItemCPP.hpp"
#include "SharedEnumsCPP.hpp"

MoveHistoryItemCpp::MoveHistoryItemCpp(int index, MyCppEnums::PlayerObject player)
: index(index), player(player) {}

int MoveHistoryItemCpp::getIndex() const { return index; }
MyCppEnums::PlayerObject MoveHistoryItemCpp::getPlayer() const { return player; }

void MoveHistoryItemCpp::setIndex(int i) { index = i; }
void MoveHistoryItemCpp::setPlayer(MyCppEnums::PlayerObject p) { player = p; }
