//
//  RemoveEvent.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import "ReplayEvent.h"

NS_ASSUME_NONNULL_BEGIN

/**
 * An event, which represents an object on a specific index to be removed.
 */
@interface RemoveEvent : ReplayEvent

@property (nonatomic, readonly) NSInteger index;

// Override init 
- (instancetype)initWithIndex:(NSInteger)index NS_DESIGNATED_INITIALIZER;
// Disbale standard inits
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
