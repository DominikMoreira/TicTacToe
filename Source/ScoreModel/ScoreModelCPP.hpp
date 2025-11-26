//
//  ScoreModelCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 17.11.25.
//

#ifndef ScoreModelCPP_hpp
#define ScoreModelCPP_hpp

#include <stdio.h>
#include "SharedEnumsCPP.hpp"

class ScoreModelCpp {
private:
	int xWins;
	int oWins;

public:
	ScoreModelCpp();
	void addScore(MyCppEnums::PlayerObject player);
	void resetScores();
	int getXWins() const;
	int getOWins() const;
};

#endif /* ScoreModelCPP_hpp */
