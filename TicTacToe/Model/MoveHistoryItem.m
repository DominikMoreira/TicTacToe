//
//  MoveHistoryItem.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 03.11.25.
//

#import "MoveHistoryItem.h"

@implementation MoveHistoryItem

- (instancetype)initWithIndex:(NSInteger)index player:(PlayerObject)player {
	self = [super init];
	if (self) {
		_index = index;
		_player = player;
	}
	return self;
}

@end
