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
#import "TimerModelObjC.h"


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

// Dependencies
@property (nonatomic, strong, readwrite) id<ScoreDataProtocol> scoreModel;
@property (nonatomic, strong, readwrite) id<TimerModelProtocol> timerModel;

// --- private properties - only known inside class ---
@property (nonatomic, assign) BOOL didCelebrate;
@property (nonatomic, assign) BOOL hasStarted;
@property (nonatomic, strong, readwrite) NSMutableArray<MoveHistoryItem *> *moveHistory;
@end

#pragma mark - Implementation
@implementation TicTacModel

#pragma mark - Constructor
- (instancetype)initWithScoreModel:(id<ScoreDataProtocol>)scoreModel
						timerModel:(id<TimerModelProtocol>)timerModel {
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
			self.activeAlert = [GameAlert timeoutAlert];
		}
	}
}

#pragma mark - Public Game Logic
- (void)resetGame {
	self.board = [NSMutableArray array];
	for (int i = 0; i < 9; i++) {
		[_board addObject:[NSNull null]];
	}

	self.tempBoard = [NSMutableArray arrayWithArray:self.board]; // tempBoard ist eine Kopie
	self.activePlayer = PlayerObjectX;
	self.winner = 0;
	self.hasWon = NO;
	self.isDrawFlag = NO;
	self.hasPendingMoves = NO;
	self.activeAlert = nil;
	self.confettiCount = 0;
	self.didCelebrate = NO;
	self.hasStarted = NO;
	self.moveHistory = [NSMutableArray array];
	[self.timerModel reset];

}

- (void)buttonPressedAtIndex:(NSInteger)index {
	if ([self.board[index] isKindOfClass:[NSNumber class]] || self.winner != 0 || self.timerModel.isTimeout) {
		if (self.timerModel.isTimeout) {
			[self timerDidChangeState:self.timerModel];
		}
		return;
	}

	// First move of game
	if (!self.hasStarted) {
		self.hasStarted = YES;
		[self.timerModel startTimer:self.activePlayer];
	}

	// Execute move
	[[self mutableArrayValueForKey:@"board"] replaceObjectAtIndex:index withObject:@(self.activePlayer)];
	[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:index withObject:@(self.activePlayer)];

	// add move to history
	MoveHistoryItem *historyItem = [[MoveHistoryItem alloc] initWithIndex:index player:self.activePlayer];
	[[self mutableArrayValueForKey:@"moveHistory"] addObject:historyItem];

	if ([self checkWinner]) {
		self.winner = self.activePlayer;
		self.hasWon = YES;
		self.activeAlert = [GameAlert playerWonAlertWithPlayer:self.activePlayer];
		[self.timerModel pause];

	} else if ([self isDraw]) {
		self.isDrawFlag = YES;
		self.activeAlert = [GameAlert drawAlert];
		[self.timerModel pause];

	} else {
		// Kein Gewinner & kein Unentschieden -> Spieler wechseln
		self.activePlayer = (self.activePlayer == PlayerObjectX) ? PlayerObjectO : PlayerObjectX;
		[self.timerModel switchPlayer];
	}
}

- (NSString *)buttonLabel:(NSInteger)index {
	id playerObject = self.board[index];
	if ([playerObject isKindOfClass:[NSNumber class]]) {
		PlayerObject player = [playerObject integerValue];
		return (player == PlayerObjectX) ? @"X" : @"O";
	}

	id tempPlayerObject = self.tempBoard[index];
	if ([tempPlayerObject isKindOfClass:[NSNumber class]]) {
		PlayerObject tempPlayer = [tempPlayerObject integerValue];
		return (tempPlayer == PlayerObjectX) ? @"X" : @"O";
	}
	return @"";
}

//- (void)setGameMode:(ObjCInputMode)mode {
//	self.gameMode = mode;
//	NSLog(@"Game mode set to: %ld", (long)self.gameMode);
//
//}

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

		if ([self.board[a] isKindOfClass:[NSNumber class]] &&
			[self.board[a] isEqualToNumber:@(self.activePlayer)] &&
			[self.board[b] isKindOfClass:[NSNumber class]] &&
			[self.board[b] isEqualToNumber:@(self.activePlayer)] &&
			[self.board[c] isKindOfClass:[NSNumber class]] &&
			[self.board[c] isEqualToNumber:@(self.activePlayer)]) {
			won = YES;
			break;
		}
	}

	if (won && !self.didCelebrate) {
//		self.didCelebrate = YES;
//		self.confettiCount +=1;

		[self.scoreModel addScore:self.activePlayer];
	}
	return won;
}

- (BOOL)isDraw {
	return ![self.board containsObject:[NSNull null]];
}

#pragma mark - Temporary Moves & Drag Drop
- (void)addTempMoveAtIndex:(NSInteger)index {
	// Guards
	if (self.timerModel.isTimeout ||
		[self.board[index] isKindOfClass:[NSNumber class]] ||
		[self.tempBoard[index] isKindOfClass:[NSNumber class]]) {
		return;
	}

	// add temp move
	[[self mutableArrayValueForKey:@"tempBoard"] replaceObjectAtIndex:index withObject:@(self.activePlayer)];

	// update game state
	if (!self.hasPendingMoves) {
		self.hasPendingMoves = YES;
	}

	// update move-history
	MoveHistoryItem *historyItem = [[MoveHistoryItem alloc]
									initWithIndex:index player: self.activePlayer];
	[[self mutableArrayValueForKey:@"moveHistory"] addObject:historyItem];
}

- (void)removeTempMoveAtIndex:(NSInteger)index {
	// only return if there is NO temp piece at index
	if (self.timerModel.isTimeout ||
		[self.board[index] isKindOfClass:[NSNumber class]] ||
		![self.tempBoard[index] isKindOfClass:[NSNumber class]]) {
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
	for (NSUInteger i = 0; i < self.tempBoard.count; i++) {
		if ([self.tempBoard[i] isKindOfClass:[NSNumber class]] && ![_board[i] isKindOfClass:[NSNumber class]]) {
			stillHasPendingMoves = YES;
			break;
		}
	}

	if (self.hasPendingMoves != stillHasPendingMoves) {
		self.hasPendingMoves = stillHasPendingMoves;
	}
}

- (void)clearTempMoves {
	self.tempBoard = [self.board mutableCopy];
	self.hasPendingMoves = NO;
}

- (void)commitTempMoves {
	if (self.timerModel.isTimeout || !self.hasPendingMoves) {
		return;
	}

	// Find last move
	MoveHistoryItem *lastMove = [self.moveHistory lastObject];
	if (lastMove) {
		[self buttonPressedAtIndex:lastMove.index];
	}

	[self clearTempMoves];
}

- (void)handleDrop:(PlayerObject)player sourceIndex:(NSNumber *)sourceIndex destinationIndex:(NSInteger)destinationIndex {
	if (self.timerModel.isTimeout) {
		[self timerDidChangeState:self.timerModel];
		return;
	}

	if ([self.board[destinationIndex] isKindOfClass:[NSNumber class]]) {
		return;
	}

	BOOL cellHasTempPiece = [self.tempBoard[destinationIndex] isKindOfClass:[NSNumber class]];
	if (sourceIndex) {
		// moving a Temp-Piece
		NSInteger srcIdx = [sourceIndex integerValue];

		if (![self.tempBoard[srcIdx] isEqualToNumber:@(player)]) {
			return;
		}

		// Use the existing APIs so history and flags stay consistent
		if (srcIdx == destinationIndex) {
			return; // no-op drag onto the same cell
		}

		[self removeTempMoveAtIndex:srcIdx];
		[self addTempMoveAtIndex:destinationIndex];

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

#pragma mark - Replay methods
- (NSArray<ReplayEvent *> *)buildReplayEvents:(NSArray<MoveHistoryItem *> *)moveHistory {
	NSMutableArray<ReplayEvent *> *events = [NSMutableArray array];
	NSInteger i = 0;
	while (i < moveHistory.count) {
		MoveHistoryItem *currentItem = moveHistory[i];

		if (i + 1 < moveHistory.count) {
			MoveHistoryItem *nextItem = moveHistory[i + 1];

			// Only pair as temp+final if SAME player and different indices (same turn, drag correction)
			if (currentItem.player == nextItem.player && currentItem.index != nextItem.index) {
				TempPlaceEvent *tempPlace = [[TempPlaceEvent alloc] initWithIndex:currentItem.index player:currentItem.player];
				[events addObject:tempPlace];

				RemoveEvent *remove = [[RemoveEvent alloc] initWithIndex:currentItem.index];
				[events addObject:remove];

				PlaceEvent *place = [[PlaceEvent alloc] initWithIndex:nextItem.index player:nextItem.player];
				[events addObject:place];

				i += 2;
				continue;
			}
		}

		// Otherwise treat as a regular final move
		PlaceEvent *place = [[PlaceEvent alloc] initWithIndex:currentItem.index player:currentItem.player];
		[events addObject:place];
		i += 1;
	}
	return [events copy];
}

// --- Spielt eine Sequenz von Events mit Pausen ab ---
- (void)replaySimple:(NSArray<ReplayEvent *> *)events completion:(void (^ __nullable)(void))completion {
	// Reset celebration state for replay runs
	self.didCelebrate = NO;

	// 1. Setze das Spielbrett für das Replay zurück.
	self.board = [NSMutableArray array];
	for (int i = 0; i < 9; i++) { [_board addObject:[NSNull null]]; }

	self.tempBoard = [NSMutableArray array];
	for (int i = 0; i < 9; i++) { [_tempBoard addObject:[NSNull null]]; }

	// 2. Führe die Abspiel-Logik auf einem Hintergrund-Thread aus,
	// um die Haupt-UI nicht zu blockieren.
	dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{

		// 3. Gehe jedes Event in der Liste durch.
		for (ReplayEvent *event in events) {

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
