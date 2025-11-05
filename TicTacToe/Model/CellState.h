//
//  CellState.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 03.11.25.
//

#import <Foundation/Foundation.h>
#import "SharedEnums.h"

NS_ASSUME_NONNULL_BEGIN

// Ein Enum zur Unterscheidung der verschiedenen Zustands-Typen.
// Das ist die "Basis" unseres Swift-Enums.
typedef NS_ENUM(NSInteger, CellStateType) {
	CellStateTypeEmpty,
	CellStateTypeOccupied,
	CellStateTypeTemporary
};


@interface CellState : NSObject

@property (nonatomic, readonly, assign) CellStateType type;
@property (nonatomic, readonly, assign) PlayerObject player;

+ (instancetype)emptyState;
+ (instancetype)occupiedStateWithPlayer:(PlayerObject)player;
+ (instancetype)temporaryStateWithPlayer:(PlayerObject)player;

- (instancetype)initWithType:(CellStateType)type player:(PlayerObject)player NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
