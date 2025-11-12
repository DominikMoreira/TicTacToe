//
//  TicTacModel.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 31.10.25.
//

#import <Foundation/Foundation.h>
#import "SharedEnums.h"
#import "GameAlert.h"
#import "TimerModelObjC.h"
#import "TimerModelProtocol.h"
#import "ScoreDataProtocol.h"

@class ScoreModelObjC, TimerModelSwiftAdapter, GameAlert, ReplayEvent, MoveHistoryItem;

NS_ASSUME_NONNULL_BEGIN

@interface TicTacModel : NSObject <TimerModelDelegate>

@property (nonatomic, strong, readonly) NSArray<id> *board;
@property (nonatomic, assign, readonly) PlayerObject activePlayer;
@property (nonatomic, assign, readonly) PlayerObject winner;
@property (nonatomic, assign, readonly) BOOL hasWon;
@property (nonatomic, assign, readonly) BOOL isDrawFlag;
@property (nonatomic, assign, readonly) NSInteger confettiCount;
@property (nonatomic, strong, readonly) NSArray<id> *tempBoard;
@property (nonatomic, assign, readonly) BOOL hasPendingMoves;
@property (nonatomic, strong, nullable, readwrite) GameAlert *activeAlert;
@property (nonatomic, strong, readonly) NSArray<MoveHistoryItem *> *moveHistory;


@property (nonatomic, strong, readonly) id<ScoreDataProtocol> scoreModel;
@property (nonatomic, strong, readonly) id<TimerModelProtocol> timerModel;

@property (nonatomic, strong) NSDate *lastUpdateTime;
@property (nonatomic, assign) ObjCInputMode gameMode;

// Initializer
- (instancetype)initWithScoreModel:(id<ScoreDataProtocol>)scoreModel 					timerModel:(id<TimerModelProtocol>)timerModel;

//  Methods
- (void)buttonPressedAtIndex:(NSInteger)index;
- (void)resetGame;
- (NSString *)buttonLabel:(NSInteger)index;
//- (void)setGameMode:(ObjCInputMode)mode;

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
