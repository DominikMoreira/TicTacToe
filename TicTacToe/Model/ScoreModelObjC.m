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

//	[self willChangeValueForKey:@"xWins"];
//	[self willChangeValueForKey:@"oWins"];

	if (playerValue == 0) {
		self.xWins++;
	} else if (playerValue == 1) {
		self.oWins++;
	}
//
//	[self didChangeValueForKey:@"xWins"];
//	[self didChangeValueForKey:@"oWins"];

}

- (void)resetScores {
//	[self willChangeValueForKey:@"xWins"];
//	[self willChangeValueForKey:@"oWins"];

	self.xWins = 0;
	self.oWins = 0;

//	[self didChangeValueForKey:@"xWins"];
//	[self didChangeValueForKey:@"oWins"];
}

@end

NS_ASSUME_NONNULL_END
