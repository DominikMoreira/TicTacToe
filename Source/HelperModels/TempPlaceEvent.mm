//
//  TempPlaceEvent.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import "TempPlaceEvent.h"
#import "TempPlaceEventCPP.hpp"
#import "SharedEnumsCPP.hpp"

@interface TempPlaceEvent ()
@property (nonatomic) TempPlaceEventCPP *cppEvent;
@end

@implementation TempPlaceEvent

- (instancetype)initWithIndex:(NSInteger)index player:(PlayerObject)player {
	self = [super init];
	if (self) {
		MyCppEnums::PlayerObject cppPlayer = static_cast<MyCppEnums::PlayerObject>(player);
		_cppEvent = new TempPlaceEventCPP((int)index, cppPlayer);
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
