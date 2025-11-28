//
//  TicTacModel.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 31.10.25.
//

#import <Foundation/Foundation.h>
#import "TicTacModelProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface TicTacModel : NSObject <TicTacModelProtocol, TimerModelDelegate>
@property (nonatomic, assign, readwrite) ObjCInputMode gameMode;
@property (nonatomic, strong, nullable, setter=setActiveAlert:) GameAlert *activeAlert;
- (instancetype)initWithScoreModel:(id<ScoreDataProtocol>)scoreModel timerModel:(id<TimerModelProtocol>)timerModel;
@end

NS_ASSUME_NONNULL_END
