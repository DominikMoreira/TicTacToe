//
//  ScoreModelObjC.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.10.25.
//

#import "ScoreModelObjC.h"
#import "ScoreModelCPP.hpp"
#import "SharedEnums.h"
#import "SharedEnumsCPP.hpp"

NS_ASSUME_NONNULL_BEGIN

@interface ScoreModelObjC () {
	ScoreModelCpp *_cppScoreModel;
}

@property (nonatomic, readwrite) NSInteger xWins;
@property (nonatomic, readwrite) NSInteger oWins;

@end

@implementation ScoreModelObjC

- (instancetype)init {
	self = [super init];
	if (self) {
		_cppScoreModel = new ScoreModelCpp();
		_xWins = 0;
		_oWins = 0;
	}
	return self;
}

- (void)addScore:(PlayerObject)player {
	MyCppEnums::PlayerObject cppPlayer = MyCppEnums::convertToCppPlayerObject((int)player);
	_cppScoreModel->addScore(cppPlayer);
	[self updateScoresFromCpp];

	if (cppPlayer == MyCppEnums::PlayerObject::X) {
		self.xWins = self.xWins + 1;
	} else if (cppPlayer == MyCppEnums::PlayerObject::O) {
		self.oWins = self.oWins + 1;
	}
}

- (void)resetScores {
	_cppScoreModel->resetScores();
	[self updateScoresFromCpp];
}

- (void)updateScoresFromCpp {
	self.xWins = _cppScoreModel->getXWins();
	self.oWins = _cppScoreModel->getOWins();
}

@end

NS_ASSUME_NONNULL_END
