//
//  RemoveEvent.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import "RemoveEvent.h"

@implementation RemoveEvent

- (instancetype)initWithIndex:(NSInteger)index {
	self = [super init];
	if (self) {
		_index = index;
	}
	return self;
}

@end
