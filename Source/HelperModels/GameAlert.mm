//
//  GameAlert.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 31.10.25.
//

#import "GameAlert.h"
#import "SharedEnums.h"
#import "SharedEnumsCPP.hpp"

// Helper-func to create a string from PlayerObject-Enum
static NSString *NSStringFromPlayerObject(PlayerObject player) {
	switch (player) {
		case PlayerObjectX:
			return @"X";
		case PlayerObjectO:
			return @"O";
	}
}

@interface GameAlert ()
@property (nonatomic) MyCppEnums::GameAlertType cppType;
@property (nonatomic, nullable, readwrite) NSNumber *player;

- (instancetype)initWithType:(GameAlertType)type player:(nullable NSNumber *)player NS_DESIGNATED_INITIALIZER;
@end

@implementation GameAlert
- (instancetype)initWithType:(GameAlertType)type player:(nullable NSNumber *)player {
	self = [super init];
	if (self) {
		_cppType = MyCppEnums::convertToCppGameAlertType((int)type);
		_player = player;
	}
	return self;
}

+ (instancetype)playerWonAlertWithPlayer:(PlayerObject)player {
	// wrap enum value into NSNumber object
	return [[self alloc] initWithType:GameAlertTypePlayerWon player:@(player)];
}

+ (instancetype)drawAlert {
	return [[self alloc] initWithType:GameAlertTypeDraw player:nil];
}

+ (instancetype)timeoutAlert {
	return [[self alloc] initWithType:GameAlertTypeTimeout player:nil];
}

- (GameAlertType)type {
	return (GameAlertType)MyCppEnums::convertFromCppGameAlertType(_cppType);
}

- (NSString *)title {
	MyCppEnums::PlayerObject cppPlayer = MyCppEnums::PlayerObject::X;

	// Debug-Ausgabe aufrufen (C++ Funktion)
	MyCppEnums::printGameAlertType(_cppType);

	if (self.player != nil) {
		cppPlayer = static_cast<MyCppEnums::PlayerObject>((int)self.player.integerValue);
	}

	std::string titleStr = MyCppEnums::getGameAlertTitle(_cppType, &cppPlayer);
	return [NSString stringWithUTF8String:titleStr.c_str()];
}
@end
