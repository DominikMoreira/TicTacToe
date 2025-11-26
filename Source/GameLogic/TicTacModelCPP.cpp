//
//  TicTacModelCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 21.11.25.
//

#include "TicTacModelCPP.hpp"
#include "PlaceEventCPP.hpp"
#include "TempPlaceEventCPP.hpp"
#include "RemoveEventCPP.hpp"
#include <thread>
#include <chrono>


#pragma mark - Helper Methods
namespace {
	bool checkWinnerHelper(const std::vector<int>& board, MyCppEnums::PlayerObject player) {
		int p = (int)player;

		// Alle Gewinnkombinationen (Indizes)
		const int winPatterns[8][3] = {
			{0,1,2}, {3,4,5}, {6,7,8}, // Horizontal
			{0,3,6}, {1,4,7}, {2,5,8}, // Vertikal
			{0,4,8}, {2,4,6}           // Diagonal
		};

		for (const auto& pattern : winPatterns) {
			if (board[pattern[0]] == p &&
				board[pattern[1]] == p &&
				board[pattern[2]] == p) {
				return true;
			}
		}
		return false;
	}

	bool isDrawHelper(const std::vector<int>& board) {
		for (int cell : board) {
			if (cell == -1) return false; // Es gibt noch ein leeres Feld (-1)
		}
		return true;
	}
}

// initializer
TicTacModelCPP::TicTacModelCPP() :
board(9, -1),
tempBoard(9, -1),
activePlayer(MyCppEnums::PlayerObject::X),
winner(MyCppEnums::PlayerObject::None),
hasWon(false),
isDrawFlag(false),
confettiCount(0),
hasPendingMoves(false),
activeAlert(MyCppEnums::GameAlertType::PlayerWon),
moveHistory(),
gameMode(MyCppEnums::InputMode::Default),
scoreModel()
//timerModel ()
{}

#pragma mark - Getter
MyCppEnums::PlayerObject TicTacModelCPP::getActivePlayer() const { return activePlayer; }
MyCppEnums::PlayerObject TicTacModelCPP::getWinner() const { return winner; }
bool TicTacModelCPP::getHasWon() const { return hasWon; }
bool TicTacModelCPP::getIsDrawFlag() const { return isDrawFlag; }
int TicTacModelCPP::getConfettiCount() const { return confettiCount; }
bool TicTacModelCPP::getHasPendingMoves() const { return hasPendingMoves; }
MyCppEnums::GameAlertType TicTacModelCPP::getActiveAlert() const { return activeAlert; }
const std::vector<MoveHistoryItemCpp>& TicTacModelCPP::getMoveHistory() const { return moveHistory; }
MyCppEnums::InputMode TicTacModelCPP::getGameMode() const { return gameMode; }
const std::vector<int>& TicTacModelCPP::getBoard() const { return board; }
const std::vector<int>& TicTacModelCPP::getTempBoard() const { return tempBoard; }
const ScoreModelCpp& TicTacModelCPP::getScoreModel() const { return scoreModel; }

#pragma mark - Methods
void TicTacModelCPP::buttonPressedAtIndex(int index) {
	// Check
	if (index < 0 || index >= board.size()) return;

	if (board[index] != -1 || winner != MyCppEnums::PlayerObject::None) {
		return;
	}

	// TODO: Timer Timeout Check hier einfügen

	// Execute Move
	int playerInt = (int)activePlayer;
	board[index] = playerInt;
	tempBoard[index] = playerInt;

	// History Entry
	MoveHistoryItemCpp historyItem(index, activePlayer);
	moveHistory.push_back(historyItem);

	// CheckWin
	if (checkWinnerHelper(board, activePlayer)) {
		winner = activePlayer;
		hasWon = true;
		activeAlert = MyCppEnums::GameAlertType::PlayerWon;
		scoreModel.addScore(activePlayer);
		// TODO: Timer Pause
	}
	else if (isDrawHelper(board)) {
		isDrawFlag = true;
		activeAlert = MyCppEnums::GameAlertType::Draw;
		// TODO: Timer Pause
	}
	else {
		// Change player
		activePlayer = (activePlayer == MyCppEnums::PlayerObject::X) ? MyCppEnums::PlayerObject::O : MyCppEnums::PlayerObject::X;
		// TODO: Timer SWITCH
	}
}

void TicTacModelCPP::resetGame() {
	std::fill(board.begin(), board.end(), -1);
	std::fill(tempBoard.begin(), tempBoard.end(), -1);

	activePlayer = MyCppEnums::PlayerObject::X;
	winner = MyCppEnums::PlayerObject::None;
	hasWon = false;
	isDrawFlag = false;
	hasPendingMoves = false;
	activeAlert = MyCppEnums::GameAlertType::Draw;
	confettiCount = 0;
	didCelebrate = false;
	hasStarted = false;
	moveHistory.clear();
	// TODO: Timer Reset

}

std::string TicTacModelCPP::buttonLabel(int index) const {
	if (index < 0 || index >= board.size()) return "";
	// Preview - Drag and Drop
	int val = tempBoard[index];
	if (val == (int)MyCppEnums::PlayerObject::X) return "X";
	if (val == (int)MyCppEnums::PlayerObject::O) return "O";
	return "";
}

#pragma mark - TempMoves
void TicTacModelCPP::addTempMoveAtIndex(int index) {
	if (index < 0 || index >=9) return;

	// temp move
	tempBoard[index] = (int)activePlayer;

	if (!hasPendingMoves) {
		hasPendingMoves = true;
	}

	// move-history
	moveHistory.push_back(MoveHistoryItemCpp(index, activePlayer));
}

void TicTacModelCPP::removeTempMoveAtIndex(int index) {
	if (index < 0|| index >= 9 ) return;

	if (board[index] == - 1 || tempBoard[index] == -1) return;
	tempBoard[index] = -1;

	// Undo-Move: Remove last entry from history
	if (!moveHistory.empty()) {
		if (moveHistory.back().getIndex() == index) {
			moveHistory.pop_back();
		}
	}

	// check if there are pending-moves
	bool stillHasPendingMoves = false;
	for (int i = 0; i < tempBoard.size(); i++) {
		if (tempBoard[i] != -1 && board[i] == -1) {
			stillHasPendingMoves = true;
			break;
		}
	}
	hasPendingMoves = stillHasPendingMoves;
}

void TicTacModelCPP::clearTempMoves() {
	tempBoard = board;
	hasPendingMoves = false;

}

void TicTacModelCPP::commitTempMoves() {
	if (!hasPendingMoves) return;

	// Find last move
	if (!moveHistory.empty()) {
		MoveHistoryItemCpp lastMove = moveHistory.back();

		int idx = lastMove.getIndex();
		clearTempMoves();
		buttonPressedAtIndex(idx);
	}
}

#pragma mark - Replay
std::vector<std::shared_ptr<ReplayEventCPP>> TicTacModelCPP::buildReplayEvents(const std::vector<MoveHistoryItemCpp>& history) {
	std::vector<std::shared_ptr<ReplayEventCPP>> events;
	int i = 0;

	while (i < history.size()) {
		const auto& currentItem = history[i];

		// Check auf "Drag Correction" Paar
		if (i + 1 < history.size()) {
			const auto& nextItem = history[i+1];

			// Wenn gleicher Spieler, aber anderer Index -> Es war eine Drag-Korrektur
			if (currentItem.getPlayer() == nextItem.getPlayer() && currentItem.getIndex() != nextItem.getIndex()) {

				// 1. TempPlace am alten Ort
				events.push_back(std::make_shared<TempPlaceEventCPP>(currentItem.getIndex(), currentItem.getPlayer()));

				// 2. Remove am alten Ort (Achtung: RemoveEventCPP nimmt nur Index!)
				events.push_back(std::make_shared<RemoveEventCPP>(currentItem.getIndex()));

				// 3. Place am neuen Ort (dies wird im nächsten Loop-Durchlauf *nicht* nochmal behandelt, da wir i um 2 erhöhen)
				events.push_back(std::make_shared<PlaceEventCPP>(nextItem.getIndex(), nextItem.getPlayer()));

				i += 2; // Wir haben currentItem UND nextItem verarbeitet
				continue;
			}
		}

		// Normaler Zug (Keine Korrektur)
		events.push_back(std::make_shared<PlaceEventCPP>(currentItem.getIndex(), currentItem.getPlayer()));
		i++;
	}

	return events;
}

void TicTacModelCPP::replaySimple(const std::vector<std::shared_ptr<ReplayEventCPP>>& events, std::function<void()> completion) {

	// 1. Reset des Boards für den visuellen Start
	std::fill(board.begin(), board.end(), -1);
	std::fill(tempBoard.begin(), tempBoard.end(), -1);

	// 2. Starte Hintergrund-Thread (Ersatz für dispatch_async)
	// Wir "kapern" (capture) 'this', 'events' und 'completion', damit sie im Thread verfügbar sind.
	std::thread([this, events, completion]() {

		for (const auto& eventPtr : events) {
			// 3. Künstliche Verzögerung für die Animation
			std::this_thread::sleep_for(std::chrono::milliseconds(600));

			// 4. Typ-Unterscheidung (Casting)

			// Fall A: Ist es ein TempPlaceEvent?
			if (auto tempEvent = std::dynamic_pointer_cast<TempPlaceEventCPP>(eventPtr)) {
				// Zugriff auf spezifische Methoden von TempPlaceEventCPP möglich
				this->tempBoard[tempEvent->getIndex()] = (int)tempEvent->getPlayer();
			}

			// Fall B: Ist es ein RemoveEvent?
			else if (auto removeEvent = std::dynamic_pointer_cast<RemoveEventCPP>(eventPtr)) {
				// Remove löscht nur aus dem TempBoard
				this->tempBoard[removeEvent->getIndex()] = -1;
			}

			// Fall C: Ist es ein PlaceEvent? (Der finale Zug)
			else if (auto placeEvent = std::dynamic_pointer_cast<PlaceEventCPP>(eventPtr)) {
				int idx = placeEvent->getIndex();
				// Temp bereinigen
				this->tempBoard[idx] = -1;
				// Fest ins Board schreiben
				this->board[idx] = (int)placeEvent->getPlayer();
			}

			// HINWEIS: Da wir hier im Hintergrund-Thread sind, bekommt die UI
			// die Änderungen an 'board'/'tempBoard' nicht automatisch mit.
			// Dein Objective-C Wrapper (TicTacModel.mm) muss diese Variablen
			// beobachten oder pollen, um die UI zu aktualisieren.
		}

		// 5. Abschluss-Callback aufrufen
		if (completion) {
			completion();
		}

	}).detach(); // .detach() lässt den Thread unabhängig weiterlaufen
}



#pragma mark - Drag & Drop
void TicTacModelCPP::handleDrop(MyCppEnums::PlayerObject player, std::optional<int>sourceIndex, int destinationIndex) {

	// validate
	if (destinationIndex < 0 || destinationIndex >= 9) return;
	if (board[destinationIndex] != -1) return; // target occupied
	if (player != activePlayer) return; // wrong player

	bool cellHasTempPiece = (tempBoard[destinationIndex] != -1);

	if (sourceIndex.has_value()) {
		// move temp piece
		int srcIdx = sourceIndex.value();

		// check if its our piece
		if (tempBoard[srcIdx] != (int)player) return;
		if (srcIdx == destinationIndex) return; // no-op drag onto the same cell

		removeTempMoveAtIndex(srcIdx);
		addTempMoveAtIndex(destinationIndex);
	} else {
		// new piece
		if (cellHasTempPiece) {
			removeTempMoveAtIndex(destinationIndex);
		} else {
			addTempMoveAtIndex(destinationIndex);
		}
	}
}
