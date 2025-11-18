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

#pragma mark - InputMode
typedef NS_ENUM(NSInteger, ObjCInputMode) {
    ObjCInputModeTap,
    ObjCInputModeDrag
};

#pragma mark - GameAlertType
typedef NS_ENUM(NSInteger, GameAlertType) {
	GameAlertTypePlayerWon,
	GameAlertTypeDraw,
	GameAlertTypeTimeout,
};

#endif /* SharedEnums_h */
