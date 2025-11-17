//
//  ScoreModelObjC.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.10.25.
//

#import "ScoreModelObjC.h"
#import "SharedEnums.h"
#import "SharedEnumsCPP.hpp"

NS_ASSUME_NONNULL_BEGIN

@interface ScoreModelObjC ()
@property (nonatomic, readwrite) NSInteger xWins;
@property (nonatomic, readwrite) NSInteger oWins;
@end

@implementation ScoreModelObjC

- (instancetype)init {
	self = [super init];
	if (self) {
		_xWins = 0;
		_oWins = 0;
	}
	return self;
}

- (void)addScore:(PlayerObject)player {
	MyCppEnums::PlayerObject cppPlayer;
	switch (player) {
		case PlayerObjectX:
			cppPlayer = MyCppEnums::PlayerObject::X;
			break;
		case PlayerObjectO:
			cppPlayer = MyCppEnums::PlayerObject::O;
			break;
	}

	if (cppPlayer == MyCppEnums::PlayerObject::X) {
		self.xWins = self.xWins + 1;
	} else if (cppPlayer == MyCppEnums::PlayerObject::O) {
		self.oWins = self.oWins + 1;
	}
}

- (void)resetScores {
	self.xWins = 0;
	self.oWins = 0;
}

@end

NS_ASSUME_NONNULL_END
