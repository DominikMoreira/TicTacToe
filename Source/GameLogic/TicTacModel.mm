//
//  TicTacModel.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 31.10.25.
//

#import "TicTacModel.h"

// Objective-C Imports
#import "ScoreModelObjC.h"
#import "GameAlert.h"
#import "MoveHistoryItem.h"
#import "TempPlaceEvent.h"
#import "RemoveEvent.h"
#import "PlaceEvent.h"
#import "TimerModelObjC.h"
#import "SharedEnums.h"

// C++ Imports
#include "TicTacModelCPP.hpp"
#include "SharedEnumsCPP.hpp"
#include "PlaceEventCPP.hpp"
#include "TempPlaceEventCPP.hpp"
#include "RemoveEventCPP.hpp"
#include <vector>


#pragma mark - Class Extension
// Make properties writeable internally
@interface TicTacModel () {
	TicTacModelCPP* _cppModel;
}
@property (nonatomic, strong, readwrite) NSMutableArray<id> *board;
@property (nonatomic, assign, readwrite) PlayerObject activePlayer;
@property (nonatomic, assign, readwrite) PlayerObject winner;
@property (nonatomic, assign, readwrite) BOOL hasWon;
@property (nonatomic, assign, readwrite) BOOL isDrawFlag;
@property (nonatomic, assign, readwrite) NSInteger confettiCount;
@property (nonatomic, strong, readwrite) NSMutableArray<id> *tempBoard;
@property (nonatomic, assign, readwrite) BOOL hasPendingMoves;

// Dependencies
@property (nonatomic, strong, readwrite) id<ScoreDataProtocol> scoreModel;
@property (nonatomic, strong, readwrite) id<TimerModelProtocol> timerModel;

// --- private properties - only known inside class ---
@property (nonatomic, assign) BOOL didCelebrate;
@property (nonatomic, assign) BOOL hasStarted;
@property (nonatomic, strong, readwrite) NSMutableArray<MoveHistoryItem *> *moveHistory;
@end

#pragma mark - Implementation & Constructor
@implementation TicTacModel
- (instancetype)initWithScoreModel:(id<ScoreDataProtocol>)scoreModel
						timerModel:(id<TimerModelProtocol>)timerModel {
	self = [super init];
	if (self) {
		_scoreModel = scoreModel;
		_timerModel = timerModel;
		_cppModel = new TicTacModelCPP();
		[self syncStateFromCPP]; // Initialen State synchronisieren (C++ -> ObjC)
		[self resetGame];
	}
	return self;
}

- (void)dealloc {
	delete _cppModel;
}

#pragma mark - Helper Methods for state sync
- (void)syncStateFromCPP {
	if (!_cppModel) return;

	// 1. Board Synchronisieren
	std::vector<int> cppBoard = _cppModel->getBoard();
	NSMutableArray *newBoard = [NSMutableArray arrayWithCapacity:9];
	for (int cell : cppBoard) {
		if (cell == -1) {
			[newBoard addObject:[NSNull null]];
		} else {
			// 1 = X, 2 = O (wie im Enum)
			[newBoard addObject:@(cell)];
		}
	}
	self.board = newBoard;

	// 2. TempBoard Synchronisieren
	std::vector<int> cppTempBoard = _cppModel->getTempBoard();
	NSMutableArray *newTempBoard = [NSMutableArray arrayWithCapacity:9];
	for (int cell : cppTempBoard) {
		if (cell == -1) {
			[newTempBoard addObject:[NSNull null]];
		} else {
			[newTempBoard addObject:@(cell)];
		}
	}
	self.tempBoard = newTempBoard;

	// 3. Einfache States
	// Konvertierung von C++ Enum zu ObjC Enum via Integer-Cast (sicherstellen, dass Enums matchen!)
	self.activePlayer = (PlayerObject)_cppModel->getActivePlayer();
	self.winner = (PlayerObject)_cppModel->getWinner();
	self.hasWon = _cppModel->getHasWon();
	self.isDrawFlag = _cppModel->getIsDrawFlag();
	self.confettiCount = _cppModel->getConfettiCount();
	self.hasPendingMoves = _cppModel->getHasPendingMoves();

	// 4. Alerts Abgleichen
	MyCppEnums::GameAlertType cppAlert = _cppModel->getActiveAlert();

	// Wenn C++ sagt "jemand hat gewonnen" und wir haben das UI noch nicht geupdatet:
	if (self.hasWon && self.activeAlert == nil) {
		self.activeAlert = [GameAlert playerWonAlertWithPlayer:self.winner];
		[self.scoreModel addScore:self.winner];
		[self.timerModel pause];
	} else if (self.isDrawFlag && self.activeAlert == nil) {
		self.activeAlert = [GameAlert drawAlert];
		[self.timerModel pause];
	}

	// 5. Move History
	// Hier könnten wir theoretisch auch die komplette History neu aufbauen,
	// aber für die Anzeige reicht oft der aktuelle Board-Zustand.
	// Falls du die History Liste brauchst:
	// self.moveHistory = [self convertCppHistoryToObjC:_cppModel->getMoveHistory()];
}

#pragma mark - TimerModelDelegate
// Diese Methode wird vom TimerModelObjC aufgerufen, wann immer sich sein Zustand ändert.
- (void)timerDidChangeState:(TimerModelObjC *)timer {
	if (timer.isTimeout) {

		if (self.activeAlert.type != GameAlertTypeTimeout) {
			self.activeAlert = [GameAlert timeoutAlert];
		}
	}
}

#pragma mark - Public Game Logic
- (void)resetGame {
	_cppModel->resetGame();
	[self.timerModel reset];
	[self syncStateFromCPP];

}

- (void)buttonPressedAtIndex:(NSInteger)index {
	if (index < 0 || index >= 9) return;

	if ([self.timerModel isTimeout]) {
		if (self.activeAlert.type != GameAlertTypeTimeout) {
			self.activeAlert = [GameAlert timeoutAlert];
		}
		return;
	}

	// Timer Start at first move
	if (!self.hasStarted) {
		self.hasStarted = YES;
		[self.timerModel startTimer:self.activePlayer];
	}

	_cppModel->buttonPressedAtIndex((int)index);
	[self syncStateFromCPP];
	[self.timerModel switchPlayer];
}

- (NSString *)buttonLabel:(NSInteger)index {
	std::string label = _cppModel->buttonLabel((int)index);
	return [NSString stringWithUTF8String:label.c_str()];
}

//- (void)setGameMode:(ObjCInputMode)mode {
//	self.gameMode = mode;
//	NSLog(@"Game mode set to: %ld", (long)self.gameMode);
//
//}

#pragma mark - Temporary Moves & Drag Drop
- (void)addTempMoveAtIndex:(NSInteger)index {
	_cppModel->addTempMoveAtIndex((int)index);
	[self syncStateFromCPP];
}

- (void)removeTempMoveAtIndex:(NSInteger)index {
	_cppModel->removeTempMoveAtIndex((int)index);
	[self syncStateFromCPP];
}

- (void)clearTempMoves {
	_cppModel->clearTempMoves();
	[self syncStateFromCPP];
}

- (void)commitTempMoves {
	_cppModel->commitTempMoves();
	[self syncStateFromCPP];
}

- (void)handleDrop:(PlayerObject)player sourceIndex:(NSNumber *)sourceIndex destinationIndex:(NSInteger)destinationIndex {

	std::optional<int> srcIdx;
	if (sourceIndex != nil) {
		srcIdx = [sourceIndex intValue];
	}

	MyCppEnums::PlayerObject cppPlayer = (MyCppEnums::PlayerObject)player;

	_cppModel->handleDrop(cppPlayer, srcIdx, (int)destinationIndex);
	[self syncStateFromCPP];
}

#pragma mark - Replay methods
- (NSArray *)buildReplayEvents:(NSArray *)moveHistory {
	auto cppEvents = _cppModel->buildReplayEvents(_cppModel->getMoveHistory());

	// 2. Konvertiere C++ Events in Objective-C Objekte für den Rückgabewert
	NSMutableArray *objcEvents = [NSMutableArray array];

	for (const auto& eventPtr : cppEvents) {
		if (auto temp = std::dynamic_pointer_cast<TempPlaceEventCPP>(eventPtr)) {
			// TempPlaceEventCPP -> TempPlaceEvent (ObjC)
			TempPlaceEvent *objEvent = [[TempPlaceEvent alloc] initWithIndex:temp->getIndex()
																	  player:(PlayerObject)temp->getPlayer()];
			[objcEvents addObject:objEvent];
		}
		else if (auto rem = std::dynamic_pointer_cast<RemoveEventCPP>(eventPtr)) {
			// RemoveEventCPP -> RemoveEvent (ObjC)
			RemoveEvent *objEvent = [[RemoveEvent alloc] initWithIndex:rem->getIndex()];
			[objcEvents addObject:objEvent];
		}
		else if (auto pl = std::dynamic_pointer_cast<PlaceEventCPP>(eventPtr)) {
			// PlaceEventCPP -> PlaceEvent (ObjC)
			PlaceEvent *objEvent = [[PlaceEvent alloc] initWithIndex:pl->getIndex()
															  player:(PlayerObject)pl->getPlayer()];
			[objcEvents addObject:objEvent];
		}
	}

	return objcEvents;
}

- (void)replaySimple:(NSArray *)events completion:(void (^)(void))completion {
	// Hier konvertieren wir die Objective-C Events zurück zu C++ Smart Pointern,
	// damit wir die C++ Methode 'replaySimple' nutzen können.

	std::vector<std::shared_ptr<ReplayEventCPP>> cppEvents;

	for (id event in events) {
		if ([event isKindOfClass:[TempPlaceEvent class]]) {
			TempPlaceEvent *e = (TempPlaceEvent *)event;
			cppEvents.push_back(std::make_shared<TempPlaceEventCPP>((int)e.index, (MyCppEnums::PlayerObject)e.player));
		}
		else if ([event isKindOfClass:[RemoveEvent class]]) {
			RemoveEvent *e = (RemoveEvent *)event;
			cppEvents.push_back(std::make_shared<RemoveEventCPP>((int)e.index));
		}
		else if ([event isKindOfClass:[PlaceEvent class]]) {
			PlaceEvent *e = (PlaceEvent *)event;
			cppEvents.push_back(std::make_shared<PlaceEventCPP>((int)e.index, (MyCppEnums::PlayerObject)e.player));
		}
	}

	// WICHTIG: C++ Callback (std::function) auf Objective-C Block mappen
	// Wir müssen 'self' weak oder strong capturen, hier ist 'self' sicher, solange das Replay läuft.
	// Der C++ Thread ruft diesen Lambda auf, wenn er fertig ist.
	auto completionLambda = [self, completion]() {
		// Da wir UI Updates (syncStateFromCPP setzt Properties) machen, müssen wir auf den Main Thread
		dispatch_async(dispatch_get_main_queue(), ^{
			// Finalen Status synchronisieren (damit das Board am Ende sauber aussieht)
			[self syncStateFromCPP];

			// Completion Block ausführen
			if (completion) {
				completion();
			}
		});
	};

	// Aufruf der C++ Methode
	_cppModel->replaySimple(cppEvents, completionLambda);
}

@end
