//
//  PlaceEvent.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import "PlaceEvent.h"
#import "PlaceEventCPP.hpp"
#import "SharedEnumsCPP.hpp"

@interface PlaceEvent()
@property (nonatomic) PlaceEventCPP *cppEvent;
@end

@implementation PlaceEvent

- (instancetype)initWithIndex:(NSInteger)index player:(PlayerObject)player {
	self = [super init];
	if (self) {
		MyCppEnums::PlayerObject cppPlayer = static_cast<MyCppEnums::PlayerObject>(player);
		_cppEvent = new PlaceEventCPP((int)index, cppPlayer);
	}
	return self;
}

- (NSInteger)index {
	return _cppEvent->getIndex();
}

- (PlayerObject)player {
	return (PlayerObject)_cppEvent->getPlayer();
}

- (void)dealloc {
	delete _cppEvent;
}

@end
