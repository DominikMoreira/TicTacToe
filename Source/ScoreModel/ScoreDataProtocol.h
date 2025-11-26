//
//  ScoreDataProtocol.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.10.25.
//
#import <Foundation/Foundation.h>
#import "SharedEnums.h"

#ifndef ScoreDataProtocol_h
#define ScoreDataProtocol_h

@protocol ScoreDataProtocol <NSObject>
@property (nonatomic, readonly) NSInteger xWins;
@property (nonatomic, readonly) NSInteger oWins;
- (void)addScore:(PlayerObject)playerValue;
- (void)resetScores;
@end

#endif /* ScoreDataProtocol_h */
