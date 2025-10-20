//
//  ScoreModelObjC.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.10.25.
//

#import <Foundation/Foundation.h>
#import "ScoreDataProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface ScoreModelObjC : NSObject

@property (nonatomic) NSInteger xWins;
@property (nonatomic) NSInteger oWins;

- (void)addScore:(NSInteger)playerValue;
- (void)resetScores;

@end

NS_ASSUME_NONNULL_END
