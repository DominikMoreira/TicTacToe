//
//  TicTacModelCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 21.11.25.
//

#ifndef TicTacModelCPP_hpp
#define TicTacModelCPP_hpp

#include <stdio.h>
#include <vector>
#include <string>
#include <functional>
#include <memory>
#include "SharedEnumsCPP.hpp"
#include "MoveHistoryItemCPP.hpp"
#include "ScoreModelCPP.hpp"
#include "ReplayEventCPP.hpp"


class TicTacModelCPP {
private:
#pragma mark - GameStates
	std::vector<int> board;
	std::vector<int> tempBoard;
	MyCppEnums::PlayerObject activePlayer;
	MyCppEnums::PlayerObject winner;
	bool hasWon;
	bool isDrawFlag;
	int confettiCount;
	bool hasPendingMoves;
	MyCppEnums::GameAlertType activeAlert;
	std::vector<MoveHistoryItemCpp> moveHistory;
	MyCppEnums::InputMode gameMode;
	bool didCelebrate;
	bool hasStarted;

#pragma mark - Dependencies
	ScoreModelCpp scoreModel;
	// timerModel - TODO: TimerModell noch auf C++ umstellen

public:
#pragma mark - Instance of Model + Getter
	TicTacModelCPP();
	// Getter Methods
	MyCppEnums::PlayerObject getActivePlayer() const;
	MyCppEnums::PlayerObject getWinner() const;
	bool getHasWon() const;
	bool getIsDrawFlag() const;
	int getConfettiCount() const;
	bool getHasPendingMoves() const;
	MyCppEnums::GameAlertType getActiveAlert() const;
	const std::vector<MoveHistoryItemCpp>& getMoveHistory() const;
	MyCppEnums::InputMode getGameMode() const;
	const std::vector<int>& getBoard() const;
	const std::vector<int>& getTempBoard() const;
	const ScoreModelCpp& getScoreModel() const;

#pragma mark - Methods
	void buttonPressedAtIndex(int index);
	void resetGame();
	std::string buttonLabel(int index) const;

#pragma mark - TempMoves
	void addTempMoveAtIndex(int index);
	void removeTempMoveAtIndex(int index);
	void clearTempMoves();
	void commitTempMoves();

#pragma mark - Replay
	// creates ReplayEvents from a Movehistory
	std::vector<std::shared_ptr<ReplayEventCPP>> buildReplayEvents(const std::vector<MoveHistoryItemCpp>& moveHistory);

	// Calls callbacks to execute ReplayEvents sequentially
	void replaySimple(const std::vector<std::shared_ptr<ReplayEventCPP>>& events,
					  std::function<void()> onStep,
					  std::function<void()> completion);

#pragma mark - Drag & Drop
	void handleDrop(MyCppEnums::PlayerObject player, std::optional<int> sourceIndex, int destinationIndex);
};

#endif /* TicTacModelCPP_hpp */
