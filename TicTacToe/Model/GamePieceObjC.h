//
//  GamePieceObjC.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 28.10.25.
//

#import <Foundation/Foundation.h>
#import <Cocoa/Cocoa.h>
#import "SharedEnums.h"

NS_ASSUME_NONNULL_BEGIN

@interface GamePieceObjC : NSObject <NSSecureCoding, NSItemProviderWriting, NSItemProviderReading, NSPasteboardWriting, NSPasteboardReading>

@property (nonatomic, readonly) PlayerObject player;
@property (nonatomic, nullable, readonly, strong) NSNumber *sourceIndex;

- (instancetype)initWithPlayer:(PlayerObject)player
				sourceIndex:(nullable NSNumber *) sourceIndex NS_DESIGNATED_INITIALIZER;

- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)new NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
