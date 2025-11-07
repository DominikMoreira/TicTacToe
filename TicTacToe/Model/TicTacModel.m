//
//  TicTacModel.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 31.10.25.
//

#import "TicTacModel.h"
#import "ScoreModelObjC.h"
#import "GameAlert.h"
#import "MoveHistoryItem.h"
#import "TempPlaceEvent.h"
#import "RemoveEvent.h"
#import "PlaceEvent.h"
#import "CellState.h"


#pragma mark - Class Extension
// Make properties writeable internally
@interface TicTacModel ()
@property (nonatomic, strong, readwrite) NSMutableArray<id> *board;
@property (nonatomic, assign, readwrite) PlayerObject activePlayer;
@property (nonatomic, assign, readwrite) PlayerObject winner;
@property (nonatomic, assign, readwrite) BOOL hasWon;
@property (nonatomic, assign, readwrite) BOOL isDrawFlag;
@property (nonatomic, assign, readwrite) NSInteger confettiCount;
@property (nonatomic, strong, readwrite) NSMutableArray<id> *tempBoard;
@property (nonatomic, assign, readwrite) BOOL hasPendingMoves;
@property (nonatomic, strong, nullable, readwrite) GameAlert *activeAlert;

// --- private properties - only known inside class ---
@property (nonatomic, assign) BOOL didCelebrate;
@property (nonatomic, assign) BOOL hasStarted;
@property (nonatomic, strong, readwrite) NSMutableArray<MoveHistoryItem *> *moveHistory;
@end

#pragma mark - Implementation
@implementation TicTacModel

#pragma mark - Constructor
- (instancetype)initWithScoreModel:(ScoreModelObjC *)scoreModel timerModel:(TimerModelObjC *)timerModel {
	self = [super init];
	if (self) {
		_scoreModel = scoreModel;
		_timerModel = timerModel;

		[self resetGame];
	}
	return self;
}

#pragma mark - TimerModelDelegate
// Diese Methode wird vom TimerModelObjC aufgerufen, wann immer sich sein Zustand ändert.
- (void)timerDidChangeState:(TimerModelObjC *)timer {
	if (timer.isTimeout) {

		if (self.activeAlert.type != GameAlertTypeTimeout) {
			 [self willChangeValueForKey:@"activeAlert"];
			 _activeAlert = [GameAlert timeoutAlert];
			 [self didChangeValueForKey:@"activeAlert"];
		}
	}
}

#pragma mark - Public Game Logic
- (void)resetGame {
	[self willChangeValueForKey:@"board"];
	_board = [NSMutableArray array];
	for (int i = 0; i < 9; i++) {
		[_board addObject:[NSNull null]];
	}
	[self didChangeValueForKey:@"board"];

	[self willChangeValueForKey:@"tempBoard"];
	_tempBoard = [NSMutableArray arrayWithArray:_board]; // tempBoard ist eine Kopie
	[self didChangeValueForKey:@"tempBoard"];

	[self willChangeValueForKey:@"activePlayer"];
	_activePlayer = PlayerObjectX;
	[self didChangeValueForKey:@"activePlayer"];

	[self willChangeValueForKey:@"winner"];
	_winner = 0;
	[self didChangeValueForKey:@"winner"];

	[self willChangeValueForKey:@"hasWon"];
	_hasWon = NO;
	[self didChangeValueForKey:@"hasWon"];

	[self willChangeValueForKey:@"isDrawFlag"];
	_isDrawFlag = NO;
	[self didChangeValueForKey:@"isDrawFlag"];

	[self willChangeValueForKey:@"hasPendingMoves"];
	_hasPendingMoves = NO;
	[self didChangeValueForKey:@"hasPendingMoves"];

	[self willChangeValueForKey:@"activeAlert"];
	_activeAlert = nil;
	[self didChangeValueForKey:@"activeAlert"];

	[self willChangeValueForKey:@"confettiCount"];
	_confettiCount = 0;
	[self didChangeValueForKey:@"confettiCount"];

	_didCelebrate = NO;

	_hasStarted = NO;

	[self willChangeValueForKey:@"moveHistory"];
	_moveHistory = [NSMutableArray array];
	[self didChangeValueForKey:@"moveHistory"];

	[_timerModel reset];
}

- (void)buttonPressedAtIndex:(NSInteger)index {
	if ([_board[index] isKindOfClass:[NSNumber class]] || _winner != 0 || _timerModel.isTimeout) {
		if (_timerModel.isTimeout) {
			[self timerDidChangeState:_timerModel];
		}
		return;
	}

	// First move of game
	if (!_hasStarted) {
		_hasStarted = YES;
		[_timerModel startTimer:_activePlayer];
	}

	// Execute move
	[[self mutableArrayValueForKey:@"board"] replaceObjectAtIndex:index withObject:@(self.activePlayer)];
	[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:index withObject:@(self.activePlayer)];

	// add move to history
	MoveHistoryItem *historyItem = [[MoveHistoryItem alloc] initWithIndex:index player:_activePlayer];
	[[self mutableArrayValueForKey:@"moveHistory"] addObject:historyItem];

	NSLog(@"DEBUG movehistory %@", _moveHistory);
	NSLog(@"DEBUG historyItem: %@", historyItem);
	NSLog(@"DEBUG historyItem index: %ld, player: %ld", (long)historyItem.index, (long)historyItem.player);

	if ([self checkWinner]) {
		[self willChangeValueForKey:@"winner"];
		_winner = _activePlayer;
		[self didChangeValueForKey:@"winner"];

		[self willChangeValueForKey:@"hasWon"];
		_hasWon = YES;
		[self didChangeValueForKey:@"hasWon"];

		[self willChangeValueForKey:@"activeAlert"];
		_activeAlert = [GameAlert playerWonAlertWithPlayer:_activePlayer];
		[self didChangeValueForKey:@"activeAlert"];

		[_timerModel pause];

	} else if ([self isDraw]) {
		[self willChangeValueForKey:@"isDrawFlag"];
		_isDrawFlag = YES;
		[self didChangeValueForKey:@"isDrawFlag"];

		[self willChangeValueForKey:@"activeAlert"];
		_activeAlert = [GameAlert drawAlert];
		[self didChangeValueForKey:@"activeAlert"];

		[_timerModel pause];

	} else {
		// Kein Gewinner & kein Unentschieden -> Spieler wechseln
		[self willChangeValueForKey:@"activePlayer"];
		_activePlayer = (_activePlayer == PlayerObjectX) ? PlayerObjectO : PlayerObjectX;
		[self didChangeValueForKey:@"activePlayer"];
		[_timerModel switchPlayer];
	}
}

- (NSString *)buttonLabel:(NSInteger)index {
	id playerObject = _board[index];
	if ([playerObject isKindOfClass:[NSNumber class]]) {
		PlayerObject player = [playerObject integerValue];
		return (player == PlayerObjectX) ? @"X" : @"O";
	}

	id tempPlayerObject = _tempBoard[index];
	if ([tempPlayerObject isKindOfClass:[NSNumber class]]) {
		PlayerObject tempPlayer = [tempPlayerObject integerValue];
		return (tempPlayer == PlayerObjectX) ? @"X" : @"O";
	}

	return @"";
}

- (CellState *)stateForCellAtIndex:(NSInteger)index {
	// 1. Prüfe das permanente Spielbrett
	id playerObject = _board[index];
	if ([playerObject isKindOfClass:[NSNumber class]]) {
		PlayerObject player = [playerObject integerValue];
		return [CellState occupiedStateWithPlayer:player];
	}

	// 2. Prüfe das temporäre Spielbrett
	id tempPlayerObject = _tempBoard[index];
	if ([tempPlayerObject isKindOfClass:[NSNumber class]]) {
		PlayerObject tempPlayer = [tempPlayerObject integerValue];
		return [CellState temporaryStateWithPlayer:tempPlayer];
	}

	// 3. Wenn beide leer sind, gib den "empty"-Zustand zurück
	return [CellState emptyState];
}


#pragma mark - Private helper methods
- (BOOL)checkWinner {
	NSArray<NSArray<NSNumber *> *> *winTuples = @[
		@[@0, @1, @2], @[@3, @4, @5], @[@6, @7, @8],  	// Horizontal
		@[@0, @3, @6], @[@1, @4, @7], @[@2, @5, @8], 	// Vertikal
		@[@0, @4, @8],  @[@2, @4, @6] 					// Diagonals
	];

	BOOL won = NO;
	for (NSArray<NSNumber *> *tuple in winTuples) {
		NSInteger a = [tuple[0] integerValue];
		NSInteger b = [tuple[1] integerValue];
		NSInteger c = [tuple[2] integerValue];

		if ([_board[a] isKindOfClass:[NSNumber class]] &&
			[_board[a] isEqualToNumber:@(_activePlayer)] &&
			[_board[b] isKindOfClass:[NSNumber class]] &&
			[_board[b] isEqualToNumber:@(_activePlayer)] &&
			[_board[c] isKindOfClass:[NSNumber class]] &&
			[_board[c] isEqualToNumber:@(_activePlayer)]) {
			won = YES;
			break;
		}
	}

	if (won && !_didCelebrate) {
		_didCelebrate = YES;

		[self willChangeValueForKey:@"confettiCount"];
		_confettiCount +=1;
		[self didChangeValueForKey:@"confettiCount"];

		[_scoreModel addScore:_activePlayer];
	}
	return won;
}

- (BOOL)isDraw {
	return ![_board containsObject:[NSNull null]];
}

#pragma mark - Temporary Moves & Drag Drop
- (void)addTempMoveAtIndex:(NSInteger)index {
	// Guards
	if (_timerModel.isTimeout ||
		[_board[index] isKindOfClass:[NSNumber class]] ||
		[_tempBoard[index] isKindOfClass:[NSNumber class]]) {
		return;
	}

	// add temp move
	[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:index withObject:@(self.activePlayer)];

	// update game state
	if (!self.hasPendingMoves) {
		[self willChangeValueForKey:@"hasPendingMoves"];
		_hasPendingMoves = YES;
		[self didChangeValueForKey:@"hasPendingMoves"];
	}

	// update move-history
	MoveHistoryItem *historyItem = [[MoveHistoryItem alloc]
									initWithIndex:index player: _activePlayer];
	[[self mutableArrayValueForKey:@"moveHistory"] addObject:historyItem];
}

- (void)removeTempMoveAtIndex:(NSInteger)index {
	if (_timerModel.isTimeout ||
		[_board[index] isKindOfClass:[NSNumber class]] ||
		[_tempBoard[index] isKindOfClass:[NSNumber class]]) {
		return;
	}

	[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:index withObject:[NSNull null]];
	
	// Remove entry from history
	NSMutableArray *moveHistoryArray = [self mutableArrayValueForKey:@"moveHistory"];
	for (NSInteger i = moveHistoryArray.count - 1; i >= 0; i--) {
		MoveHistoryItem *item = moveHistoryArray[i];
		if (item.index == index) {
			[moveHistoryArray removeObjectAtIndex:i];
			break; // Remove only last entry of this field
		}
	}

	BOOL stillHasPendingMoves = NO;
	for (NSUInteger i = 0; i < _tempBoard.count; i++) {
		if ([_tempBoard[i] isKindOfClass:[NSNumber class]] && ![_board[i] isKindOfClass:[NSNumber class]]) {
			stillHasPendingMoves = YES;
			break;
		}
	}

	if (self.hasPendingMoves != stillHasPendingMoves) {
		[self willChangeValueForKey:@"hasPendingMoves"];
		_hasPendingMoves = stillHasPendingMoves;
		[self didChangeValueForKey:@"hasPendingMoves"];
	}
}

- (void)clearTempMoves {
	[self willChangeValueForKey:@"tempBoard"];
	_tempBoard = [_board mutableCopy];
	[self didChangeValueForKey:@"tempBoard"];

	[self willChangeValueForKey:@"hasPendingMoves"];
	_hasPendingMoves = NO;
	[self didChangeValueForKey:@"hasPendingMoves"];
}

- (void)commitTempMoves {
	if (_timerModel.isTimeout || !self.hasPendingMoves) {
		return;
	}

	// Find last move
	MoveHistoryItem *lastMove = [_moveHistory lastObject];
	if (lastMove) {
		[self buttonPressedAtIndex:lastMove.index];
	}

	[self clearTempMoves];
}

- (void)handleDrop:(PlayerObject)player sourceIndex:(NSNumber *)sourceIndex destinationIndex:(NSInteger)destinationIndex {
	if (_timerModel.isTimeout) {
		[self timerDidChangeState:_timerModel];
		return;
	}

	if ([_board[destinationIndex] isKindOfClass:[NSNumber class]]) {
		return;
	}

	BOOL cellHasTempPiece = [_tempBoard[destinationIndex] isKindOfClass:[NSNumber class]];
	if (sourceIndex) {
		NSInteger srcIdx = [sourceIndex integerValue];

		if (![_tempBoard[srcIdx] isEqualToNumber:@(player)]) {
			return;
		}
		[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:srcIdx withObject:[NSNull null]];
		[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:destinationIndex withObject:@(player)];
	} else {
		if (player != self.activePlayer) {
			return;
		}

		if (cellHasTempPiece) {
			[self removeTempMoveAtIndex:destinationIndex];
		} else {
			[self addTempMoveAtIndex:destinationIndex];
		}
	}
}

// TODO: Check if this is still needed -> Comment from Swift: Delete after moveHistory has been implemented in Appkit-Drop Mode
- (BOOL)prepareTempDrop:(PlayerObject)player destinationIndex:(NSInteger)destinationIndex {
	if ([_board[destinationIndex] isKindOfClass:[NSNumber class]] ||
		[_tempBoard[destinationIndex] isKindOfClass:[NSNumber class]] ||
		player != self.activePlayer) {
		return NO;
	}
	[self addTempMoveAtIndex:destinationIndex];
	return YES;
}

#pragma mark - Replay methods
- (NSArray<ReplayEvent *> *)buildReplayEvents:(NSArray<MoveHistoryItem *> *)moveHistory {
	NSMutableArray<ReplayEvent *> *events = [NSMutableArray array];
	NSLog(@"DEBUG: buildReplayEvents erreicht!");
	NSInteger i = 0;
	while (i < moveHistory.count) {
		MoveHistoryItem *currentItem = moveHistory[i];
		NSLog(@"DEBUG currentItem: %@", currentItem);
		NSLog(@"DEBUG currentItem index: %ld, player: %ld", (long)currentItem.index, (long)currentItem.player);

		if (i + 1 < moveHistory.count) {
			MoveHistoryItem *nextItem = moveHistory[i + 1];

			// Only pair as temp+final if SAME player and different indices (same turn, drag correction)
			if (currentItem.player == nextItem.player && currentItem.index != nextItem.index) {
				TempPlaceEvent *tempPlace = [[TempPlaceEvent alloc] initWithIndex:currentItem.index player:currentItem.player];
				NSLog(@"DEBUG add TempPlaceEvent - index: %ld, player: %ld", (long)currentItem.index, (long)currentItem.player);
				[events addObject:tempPlace];

				RemoveEvent *remove = [[RemoveEvent alloc] initWithIndex:currentItem.index];
				NSLog(@"DEBUG add RemoveEvent - index: %ld", (long)currentItem.index);
				[events addObject:remove];

				PlaceEvent *place = [[PlaceEvent alloc] initWithIndex:nextItem.index player:nextItem.player];
				NSLog(@"DEBUG add PlaceEvent - index: %ld, player: %ld", (long)nextItem.index, (long)nextItem.player);
				[events addObject:place];

				i += 2;
				continue;
			}
		}

		// Otherwise treat as a regular final move
		PlaceEvent *place = [[PlaceEvent alloc] initWithIndex:currentItem.index player:currentItem.player];
		NSLog(@"DEBUG add PlaceEvent (regular) - index: %ld, player: %ld", (long)currentItem.index, (long)currentItem.player);
		[events addObject:place];
		i += 1;
	}
	return [events copy];
}

// --- Spielt eine Sequenz von Events mit Pausen ab ---
- (void)replaySimple:(NSArray<ReplayEvent *> *)events completion:(void (^ __nullable)(void))completion {
	NSLog(@"DEBUG: ReplaySimple erreicht!");
	// Reset celebration state for replay runs
	_didCelebrate = NO;

	// 1. Setze das Spielbrett für das Replay zurück.
	[self willChangeValueForKey:@"board"];
	_board = [NSMutableArray array];
	for (int i = 0; i < 9; i++) { [_board addObject:[NSNull null]]; }
	[self didChangeValueForKey:@"board"];

	[self willChangeValueForKey:@"tempBoard"];
	_tempBoard = [NSMutableArray array];
	for (int i = 0; i < 9; i++) { [_tempBoard addObject:[NSNull null]]; }
	[self didChangeValueForKey:@"tempBoard"];

	NSLog(@"DEBUG: Mid of replaySimple");

	// 2. Führe die Abspiel-Logik auf einem Hintergrund-Thread aus,
	// um die Haupt-UI nicht zu blockieren.
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{

		NSLog(@"DEBUG: starting replay on background queue, events.count=%lu", (unsigned long)events.count);

		// 3. Gehe jedes Event in der Liste durch.
		for (ReplayEvent *event in events) {
			NSLog(@"DEBUG: Event: %@", event);

			// 4. PAUSE: Das ist der Ersatz für 'Task.sleep'.
			// Blockiert den *aktuellen* (Hintergrund-)Thread für 0.5 Sekunden.
			[NSThread sleepForTimeInterval:0.5];

			// 5. Führe die UI-Änderungen auf dem Haupt-Thread aus.
			// Alle Änderungen an Properties, die von der UI beobachtet werden,
			// MÜSSEN auf dem Main-Thread geschehen.
			dispatch_async(dispatch_get_main_queue(), ^{

				// 6. Prüfe den Typ des Events und aktualisiere das passende Brett.
				if ([event isKindOfClass:[TempPlaceEvent class]]) {
					TempPlaceEvent *tempPlaceEvent = (TempPlaceEvent *)event;
					[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:tempPlaceEvent.index withObject:@(tempPlaceEvent.player)];

				} else if ([event isKindOfClass:[RemoveEvent class]]) {
					RemoveEvent *removeEvent = (RemoveEvent *)event;
					[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:removeEvent.index withObject:[NSNull null]];

				} else if ([event isKindOfClass:[PlaceEvent class]]) {
					PlaceEvent *placeEvent = (PlaceEvent *)event;
					// Ein finaler Zug entfernt zuerst einen eventuellen temporären Stein
					// und setzt dann den permanenten.
					[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:placeEvent.index withObject:[NSNull null]];
					[[self mutableArrayValueForKey:@"board"] replaceObjectAtIndex:placeEvent.index withObject:@(placeEvent.player)];
				}
			});
		}

		// 7. Nachdem alle Events abgespielt wurden, rufen wir den optionalen
		// Completion-Handler auf dem Haupt-Thread auf.
		if (completion) {
			dispatch_async(dispatch_get_main_queue(), ^{
				completion();
			});
		}
	});
}

@end
