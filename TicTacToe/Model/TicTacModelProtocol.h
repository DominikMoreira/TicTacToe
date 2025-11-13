//
//  TicTacModelProtocol.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 12.11.25.
//
#import <Foundation/Foundation.h>
#import "SharedEnums.h"
#import "GameAlert.h"
#import "TimerModelProtocol.h"
#import "ScoreDataProtocol.h"

@class ReplayEvent, MoveHistoryItem;


#ifndef TicTacModelProtocol_h
#define TicTacModelProtocol_h

NS_ASSUME_NONNULL_BEGIN

@protocol TicTacModelProtocol <NSObject>


// Game-states
@property (nonatomic, strong, readonly) NSArray<id> *board;
@property (nonatomic, assign, readonly) PlayerObject activePlayer;
@property (nonatomic, assign, readonly) PlayerObject winner;
@property (nonatomic, assign, readonly) BOOL hasWon;
@property (nonatomic, assign, readonly) BOOL isDrawFlag;
@property (nonatomic, assign, readonly) NSInteger confettiCount;
@property (nonatomic, strong, readonly) NSArray<id> *tempBoard;
@property (nonatomic, assign, readonly) BOOL hasPendingMoves;
@property (nonatomic, strong, nullable, readonly) GameAlert *activeAlert;
@property (nonatomic, strong, readonly) NSArray<MoveHistoryItem *> *moveHistory;
@property (nonatomic, assign, readonly) ObjCInputMode gameMode;


// Dependencies
@property (nonatomic, strong, readonly) id<ScoreDataProtocol> scoreModel;
@property (nonatomic, strong, readonly) id<TimerModelProtocol> timerModel;

// Methods
- (void)buttonPressedAtIndex:(NSInteger)index;
- (void)resetGame;
- (NSString *)buttonLabel:(NSInteger)index;

// Methods - TempMoves
- (void)addTempMoveAtIndex:(NSInteger)index;
- (void)removeTempMoveAtIndex:(NSInteger)index;
- (void)clearTempMoves;
- (void)commitTempMoves;

// Methods - Replay
- (NSArray<ReplayEvent *> *)buildReplayEvents:(NSArray<MoveHistoryItem *> *)moveHistory;
- (void)replaySimple:(NSArray<ReplayEvent *> *)events completion:(void (^ _Nullable)(void))completion;

// Drag & Drop
- (void)handleDrop:(PlayerObject)player sourceIndex:(nullable NSNumber *)sourceIndex destinationIndex:(NSInteger)destinationIndex;

@end

NS_ASSUME_NONNULL_END

#endif /* TicTacModelProtocol_h */
