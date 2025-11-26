//
//  GamePieceCpp.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 18.11.25.
//

#include "GamePieceCpp.hpp"

GamePieceCpp::GamePieceCpp(MyCppEnums::PlayerObject player, std::optional<int>sourceIndex) : player(player), sourceIndex(sourceIndex) {}

MyCppEnums::PlayerObject GamePieceCpp::getPlayer() const { return player; }
std::optional<int> GamePieceCpp::getSourceIndex() const { return sourceIndex; }

void GamePieceCpp::setPlayer(MyCppEnums::PlayerObject p) { player = p; }
void GamePieceCpp::setSourceIndex(std::optional<int> index) {sourceIndex = index; }
