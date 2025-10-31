//
//  GameAlert.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 31.10.25.
//

#import <Foundation/Foundation.h>
#import "SharedEnums.h"

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, GameAlertType) {
	GameAlertTypePlayerWon,
	GameAlertTypeDraw,
	GameAlertTypeTimeout,
};

@interface GameAlert : NSObject

@property (nonatomic, readonly) GameAlertType type;
@property (nonatomic, nullable, readonly) NSNumber *player;
@property (nonatomic, readonly, copy) NSString *identifier;
@property (nonatomic, readonly, copy) NSString *title;

+ (instancetype)playerWonAlertWithPlayer:(PlayerObject)player;
+ (instancetype)drawAlert;
+ (instancetype)timeoutAlert;

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
