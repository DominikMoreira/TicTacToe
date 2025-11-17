//
//  SharedEnums.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 23.10.25.
//

#ifndef SharedEnums_h
#define SharedEnums_h

#import <Foundation/Foundation.h>

#pragma mark - PlayerObject
typedef NS_ENUM(NSInteger, PlayerObject) {
    PlayerObjectX,
    PlayerObjectO
};

@interface PlayerWrapper : NSObject
- (instancetype)initWithPlayerObject:(PlayerObject)obj;
- (void)printPlayerObjectDebug;
@end

#pragma mark - InputMode
typedef NS_ENUM(NSInteger, ObjCInputMode) {
    ObjCInputModeTap,
    ObjCInputModeDrag
};

#endif /* SharedEnums_h */
