//
//  RemoveEvent.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import "RemoveEvent.h"
#import "RemoveEventCPP.hpp"

@interface RemoveEvent ()
@property (nonatomic) RemoveEventCPP *cppEvent;
@end

@implementation RemoveEvent

- (instancetype)initWithIndex:(NSInteger)index {
	self = [super init];
	if (self) {
		_cppEvent = new RemoveEventCPP((int) index);
	}
	return self;
}

- (NSInteger)index {
	return _cppEvent->getIndex();
}

- (void)dealloc {
	delete _cppEvent;
}

@end
