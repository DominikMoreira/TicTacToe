//
//  MoveHistoryItem.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 03.11.25.
//

#import "MoveHistoryItem.h"
#import "MoveHistoryItemCPP.hpp"
#import "SharedEnums.h"

@interface MoveHistoryItem ()
@property (nonatomic) MoveHistoryItemCpp *cppItem;
@end

@implementation MoveHistoryItem

- (instancetype)initWithIndex:(NSInteger)index player:(PlayerObject)player {
	self = [super init];
	if (self) {
		int cppIndex = (int)index;
		MyCppEnums::PlayerObject cppPlayer = static_cast<MyCppEnums::PlayerObject>(player);
		_cppItem = new MoveHistoryItemCpp(cppIndex, cppPlayer);
	}
	return self;
}

- (PlayerObject)player {
	return (PlayerObject)_cppItem->getPlayer();
}

- (NSInteger)index {
	return _cppItem ? _cppItem->getIndex() : 0;
}

- (void)dealloc {
	delete _cppItem;
}

@end
