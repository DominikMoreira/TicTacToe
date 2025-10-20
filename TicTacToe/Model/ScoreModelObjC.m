//
//  ScoreModelObjC.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.10.25.
//

#import "ScoreModelObjC.h"

NS_ASSUME_NONNULL_BEGIN

@implementation ScoreModelObjC

- (instancetype)init {
	self = [super init];
	if (self) {
		_xWins = 0;
		_oWins = 0;
	}
	return self;
}

- (void)addScore:(NSInteger)playerValue {
	if (playerValue == 0) {
		self.xWins++;
	} else if (playerValue == 1) {
		self.oWins++;
	}
}

- (void)resetScores {
	self.xWins = 0;
	self.oWins = 0;
}

@end

NS_ASSUME_NONNULL_END
