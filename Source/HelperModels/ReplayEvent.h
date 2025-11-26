//
//  ReplayEvent.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 27.10.25.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/**
Base-Class used for all Replay-Events (TempPlaceEvent, RemoveEvent and PlaceEvent).

 This class should never be instantiated, it just fungates as a parent class for the above mentioned.
 */
@interface ReplayEvent : NSObject

@end

NS_ASSUME_NONNULL_END
