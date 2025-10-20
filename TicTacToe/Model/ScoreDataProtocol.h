//
//  ScoreDataProtocol.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 20.10.25.
//
#import <Foundation/Foundation.h>

#ifndef ScoreDataProtocol_h
#define ScoreDataProtocol_h

@protocol ScoreDataProtocol <NSObject>
@property (nonatomic) NSInteger xWins;
@property (nonatomic) NSInteger oWins;
- (void)addScore:(NSInteger)playerValue;
- (void)resetScores;
@end

#endif /* ScoreDataProtocol_h */
