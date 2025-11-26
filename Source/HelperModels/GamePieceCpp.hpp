//
//  GamePieceCpp.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 18.11.25.
//

#ifndef GamePieceCpp_hpp
#define GamePieceCpp_hpp

#include <stdio.h>
#include "SharedEnumsCPP.hpp"
#include <optional>

class GamePieceCpp {
private:
	MyCppEnums::PlayerObject player;
	std::optional<int> sourceIndex;

public:
	GamePieceCpp(MyCppEnums::PlayerObject player, std::optional<int> sourceIndex = std::nullopt);

	MyCppEnums::PlayerObject getPlayer() const;
	std::optional<int> getSourceIndex() const;

	void setPlayer(MyCppEnums::PlayerObject player);
	void setSourceIndex(std::optional<int> index);
};

#endif /* GamePieceCpp_hpp */
