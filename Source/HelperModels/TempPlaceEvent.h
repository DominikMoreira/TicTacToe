//
//  TempPlaceEvent.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import "ReplayEvent.h"
#import "SharedEnums.h"

NS_ASSUME_NONNULL_BEGIN

@interface TempPlaceEvent : ReplayEvent

@property (nonatomic, readonly) NSInteger index;
@property (nonatomic, readonly) PlayerObject player;

- (instancetype)initWithIndex:(NSInteger)index player:(PlayerObject)player NS_DESIGNATED_INITIALIZER;
// Disbale standard inits
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;


@end

NS_ASSUME_NONNULL_END
