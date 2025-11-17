//
//  SharedEnums.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 14.11.25.
//

#import "SharedEnums.h"
#import "SharedEnumsCPP.hpp"

#pragma mark - PlayerObject
@interface PlayerWrapper ()
@property (nonatomic) MyCppEnums::PlayerObject cppPlayerObject;
@end

@implementation PlayerWrapper {
	MyCppEnums::PlayerObject _cppPlayerObject;
}

- (instancetype)initWithPlayerObject:(PlayerObject)obj {
	self = [super init];
	if (self) {
		_cppPlayerObject = [self convertTo:obj];
	}
	return self;
}

- (void)printPlayerObjectDebug {
	MyCppEnums::printPlayerObject(_cppPlayerObject);
}

- (MyCppEnums::PlayerObject)convertTo:(PlayerObject)player {
	switch (player) {
		case PlayerObjectX:
			return MyCppEnums::PlayerObject::X;
		case PlayerObjectO:
			return MyCppEnums::PlayerObject::O;
	}
}

- (PlayerObject)convertFrom:(MyCppEnums::PlayerObject)player {
	switch (player) {
		case MyCppEnums::PlayerObject::X:
			return PlayerObjectX;
		case MyCppEnums::PlayerObject::O:
			return PlayerObjectO;
	}
}

@end
