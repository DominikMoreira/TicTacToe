//
//  GameAlert.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 31.10.25.
//

#import "GameAlert.h"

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
@property (nonatomic, readwrite) GameAlertType type;
@property (nonatomic, nullable, readwrite) NSNumber *player;

- (instancetype)initWithType:(GameAlertType)type player:(nullable NSNumber *)player NS_DESIGNATED_INITIALIZER;
@end

@implementation GameAlert
- (instancetype)initWithType:(GameAlertType)type player:(nullable NSNumber *)player {
	self = [super init];
	if (self) {
		_type = type;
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

// logic
- (NSString *)title {
	switch (self.type) {
		case GameAlertTypePlayerWon: {
			PlayerObject playerEnumValue = (PlayerObject)self.player.integerValue;
			NSString *playerString = NSStringFromPlayerObject(playerEnumValue);
			return [NSString stringWithFormat:@"Spieler %@ hat gewonnen!", playerString];
		}
		case GameAlertTypeDraw:
			return @"Unentschieden";
		case GameAlertTypeTimeout:
			return @"Timeout - Zeit abgelaufen";
	}
}
@end
