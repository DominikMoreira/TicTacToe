// TicTacModel.mm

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
#include <memory>

#pragma mark - Class Extension

@interface TicTacModel () {
	std::shared_ptr<TicTacModelCPP> _cppModel;
}

@property (nonatomic, strong, readwrite) NSMutableArray *board;
@property (nonatomic, assign, readwrite) PlayerObject activePlayer;
@property (nonatomic, assign, readwrite) PlayerObject winner;
@property (nonatomic, assign, readwrite) BOOL hasWon;
@property (nonatomic, assign, readwrite) BOOL isDrawFlag;
@property (nonatomic, assign, readwrite) NSInteger confettiCount;
@property (nonatomic, strong, readwrite) NSMutableArray *tempBoard;
@property (nonatomic, assign, readwrite) BOOL hasPendingMoves;

// Dependencies
@property (nonatomic, strong, readwrite) id scoreModel;
@property (nonatomic, strong, readwrite) id timerModel;

// private properties
@property (nonatomic, assign) BOOL didCelebrate;
@property (nonatomic, assign) BOOL hasStarted;
@property (nonatomic, strong, readwrite) NSMutableArray *moveHistory;

// Replay guard
@property (nonatomic, assign) BOOL isReplaying;

@end

#pragma mark - Implementation & Constructor

@implementation TicTacModel

- (instancetype)initWithScoreModel:(id)scoreModel
						timerModel:(id)timerModel {
	self = [super init];
	if (self) {
		_scoreModel = scoreModel;
		_timerModel = timerModel;

		_cppModel = std::make_shared<TicTacModelCPP>();

		[self syncStateFromCPP];   // Initialen State synchronisieren (C++ -> ObjC)
		[self resetGame];          // Startzustand
	}
	return self;
}

// Debug-Setter für activeAlert
- (void)setActiveAlert:(GameAlert * _Nullable)activeAlert {
//	// for logging only
//	NSString *typeString = nil;
//	if (activeAlert == nil) {
//		typeString = @"nil";
//	} else {
//		switch (activeAlert.type) {
//			case GameAlertTypePlayerWon:
//				typeString = @"PlayerWon";
//				break;
//			case GameAlertTypeDraw:
//				typeString = @"Draw";
//				break;
//			case GameAlertTypeTimeout:
//				typeString = @"Timeout";
//				break;
//			default:
//				typeString = @"Unknown";
//				break;
//		}
//	}
//
//	NSLog(@"[TicTacModel] setActiveAlert called with: %@ (ptr=%p)", typeString, activeAlert);
//
//	// WICHTIG: tatsächlichen Wert setzen
	_activeAlert = activeAlert;
}


#pragma mark - Helper Methods for state sync
- (void)syncStateFromCPP {
	if (!_cppModel) return;

	// Board
	std::vector<int> cppBoard = _cppModel->getBoard();
	NSMutableArray *newBoard = [NSMutableArray arrayWithCapacity:9];
	for (int cell : cppBoard) {
		if (cell == -1) {
			[newBoard addObject:[NSNull null]];
		} else {
			[newBoard addObject:@(cell)];
		}
	}
	self.board = newBoard;

	// tempBoard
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

	// States
	self.activePlayer   = (PlayerObject)_cppModel->getActivePlayer();
	self.winner         = (PlayerObject)_cppModel->getWinner();
	self.hasWon         = _cppModel->getHasWon();
	self.isDrawFlag     = _cppModel->getIsDrawFlag();
	self.confettiCount  = _cppModel->getConfettiCount();
	self.hasPendingMoves = _cppModel->getHasPendingMoves();
}

- (void)updateAlertsIfNeeded {
	if (self.isReplaying) { return; }

	if (self.hasWon && self.activeAlert == nil) {
		self.activeAlert = [GameAlert playerWonAlertWithPlayer:self.winner];
		[self.scoreModel addScore:self.winner];
		[self.timerModel pause];
	} else if (self.isDrawFlag && self.activeAlert == nil) {
		self.activeAlert = [GameAlert drawAlert];
		[self.timerModel pause];
	}
}

#pragma mark - TimerModelDelegate
// Diese Methode wird vom TimerModelObjC aufgerufen, wann immer sich sein Zustand ändert.
- (void)timerDidChangeState:(TimerModelObjC *)timer {
	if (timer.isTimeout) {
		if (self.isReplaying) {
			return;
		}
		if (self.activeAlert.type != GameAlertTypeTimeout) {
			self.activeAlert = [GameAlert timeoutAlert];
		}
	}
}

#pragma mark - Public Game Logic

- (void)resetGame {
	_cppModel->resetGame();

	[self.timerModel reset];

	self.activeAlert = nil;
	self.hasStarted = NO;

	// Nur State-Sync, KEINE Alerts
	[self syncStateFromCPP];
}

- (void)buttonPressedAtIndex:(NSInteger)index {
	if (index < 0 || index >= 9) return;

	if ([self.timerModel isTimeout]) {
		if (!self.isReplaying) {
			if (self.activeAlert.type != GameAlertTypeTimeout) {
				self.activeAlert = [GameAlert timeoutAlert];
			}
		}
		return;
	}

	_cppModel->buttonPressedAtIndex((int)index);
	[self syncStateFromCPP];

	[self updateAlertsIfNeeded];

	if (!self.isReplaying) {
		[self.timerModel switchPlayer];
	}
}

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

	// Mirror tap-mode behavior: alerts and timer switch
	[self updateAlertsIfNeeded];

	if (!self.isReplaying) {
		[self.timerModel switchPlayer];
	}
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

	// Convert C++ events to Objective-C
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

	self.isReplaying = YES;

	// Per-Step Callback: nach jedem Event den UI-State synchronisieren
	auto onStepLambda = [self]() {
		dispatch_async(dispatch_get_main_queue(), ^{
			[self syncStateFromCPP];
		});
	};

	// Abschluss-Callback
	auto completionLambda = [self, completion]() {
		dispatch_async(dispatch_get_main_queue(), ^{
			[self syncStateFromCPP];
			self.isReplaying = NO;

			// Completion Block ausführen
			if (completion) {
				completion();
			}
		});
	};

	_cppModel->replaySimple(cppEvents, onStepLambda, completionLambda);
}

@end
