//
//  CellState.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 03.11.25.
//

#import "CellState.h"


@interface CellState ()
@property (nonatomic, readwrite, assign) CellStateType type;
@property (nonatomic, readwrite, assign) PlayerObject player;
@end


@implementation CellState

#pragma mark - Initializer

- (instancetype)initWithType:(CellStateType)type player:(PlayerObject)player {
	self = [super init];
	if (self) {
		_type = type;
		_player = player;
	}
	return self;
}

#pragma mark - Factory Methods

+ (instancetype)emptyState {
	// Bei 'empty' ist der Spieler irrelevant, wir übergeben 0 als sicheren Standardwert.
	return [[self alloc] initWithType:CellStateTypeEmpty player:0];
}

+ (instancetype)occupiedStateWithPlayer:(PlayerObject)player {
	return [[self alloc] initWithType:CellStateTypeOccupied player:player];
}

+ (instancetype)temporaryStateWithPlayer:(PlayerObject)player {
	return [[self alloc] initWithType:CellStateTypeTemporary player:player];
}

@end
