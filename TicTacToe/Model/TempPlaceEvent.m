//
//  TempPlaceEvent.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import "TempPlaceEvent.h"

@implementation TempPlaceEvent

- (instancetype)initWithIndex:(NSInteger)index player:(PlayerObject)player {
	self = [super init];
	if (self) {
		_index = index;
		_player = player;
	}
	return self;
}
@end
