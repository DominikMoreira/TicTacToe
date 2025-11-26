//
//  MoveHistoryItem.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 03.11.25.
//

#import <Foundation/Foundation.h>
#import "SharedEnums.h"

NS_ASSUME_NONNULL_BEGIN

@interface MoveHistoryItem : NSObject

@property (nonatomic, readonly, assign) NSInteger index;
@property (nonatomic, readonly, assign) PlayerObject player;

- (instancetype)initWithIndex:(NSInteger)index player:(PlayerObject)player NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
