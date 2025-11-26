//
//  GamePieceObjC.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 28.10.25.
//

#import "GamePieceObjC.h"
#import "GamePieceCpp.hpp"
#import "SharedEnums.h"

@interface GamePieceObjC ()
@property (nonatomic) GamePieceCpp *cppPiece;
@end

@implementation GamePieceObjC

-(instancetype)initWithPlayer:(PlayerObject)player sourceIndex:(nullable NSNumber *)sourceIndex {
	self = [super init];
	if (self) {
		MyCppEnums::PlayerObject cppPlayer = static_cast<MyCppEnums::PlayerObject>(player);
		std::optional<int> cppSourceIndex = sourceIndex != nil ? std::optional<int>(sourceIndex.intValue) : std::nullopt;
		_cppPiece = new GamePieceCpp(cppPlayer, cppSourceIndex);
	}
	return self;
}

- (PlayerObject)player {
	return (PlayerObject)_cppPiece->getPlayer();
}

- (NSNumber *)sourceIndex {
	auto optIndex = _cppPiece->getSourceIndex();
	if (optIndex.has_value()) {
		return @(optIndex.value());
	}
	return nil;
}

- (void)dealloc {
	delete _cppPiece;
}

#pragma mark - --> Needed for NSSecureCoding
+ (BOOL)supportsSecureCoding {
	return YES;
}

// DECODE
- (nullable instancetype)initWithCoder:(NSCoder *)coder {
	PlayerObject player = (PlayerObject)[coder decodeIntegerForKey:@"player"];
	NSNumber *sourceIndex = [coder decodeObjectOfClass:[NSNumber class] forKey:@"sourceIndex"];

	// call initializier
	return [self initWithPlayer:player sourceIndex:sourceIndex];
}

// ENCODE
- (void)encodeWithCoder:(NSCoder *)coder {
	[coder encodeInteger:self.player forKey:@"player"];
	[coder encodeObject:self.sourceIndex forKey:@"sourceIndex"];
}

#pragma mark - NSItemProviderWriting  (SwiftUI)

// Analogie: Adressaufkleber
+ (NSArray<NSString *> *)writableTypeIdentifiersForItemProvider {
	return @[@"com.tictactoe.gamepiece"];
}

// verpacken des objekts
- (nullable NSProgress *)loadDataWithTypeIdentifier:(NSString *)typeIdentifier forItemProviderCompletionHandler:(void (^)(NSData * _Nullable, NSError * _Nullable))completionHandler {

	if ([typeIdentifier isEqualToString:@"com.tictactoe.gamepiece"]) {
		@try {
			// Das ruft im Hintergrund die 'encodeWithCoder:'-Methode auf!
			NSData *data = [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:nil];
			// Rufe den Completion Handler mit den erfolgreichen Daten auf.
			completionHandler(data, nil);
		} @catch (NSException *exception) {
			// Falls etwas schiefgeht, erstelle einen Fehler.
			NSError *error = [NSError errorWithDomain:@"com.tictactoe.archiveError" code:0 userInfo:@{NSLocalizedDescriptionKey: exception.reason}];
			completionHandler(nil, error);
		}
	}
	return nil;
}

#pragma mark - NSItemProviderReading (SwiftUI)

// 1. Sage dem System, welche "Aufkleber" wir lesen können.
+ (NSArray<NSString *> *)readableTypeIdentifiersForItemProvider {
	return @[@"com.tictactoe.gamepiece"];
}

// 2. Dies ist der "Konstruktor", der aus den Daten ein Objekt macht.
+ (nullable instancetype)objectWithItemProviderData:(NSData *)data
									 typeIdentifier:(NSString *)typeIdentifier
											  error:(NSError * _Nullable *)outError {

	if ([typeIdentifier isEqualToString:@"com.tictactoe.gamepiece"]) {
		@try {
			// Das ruft im Hintergrund unseren 'initWithCoder:'-Initializer auf!
			GamePieceObjC *piece = [NSKeyedUnarchiver unarchivedObjectOfClass:[GamePieceObjC class] fromData:data error:outError];
			return piece;
		} @catch (NSException *exception) {
			if (outError) {
				*outError = [NSError errorWithDomain:@"com.tictactoe.unarchiveError" code:0 userInfo:@{NSLocalizedDescriptionKey: exception.reason}];
			}
			return nil;
		}
	}

	return nil;
}

#pragma mark - NSPasteboardWriting (Appkit)
- (NSArray<NSPasteboardType> *)writableTypesForPasteboard:(NSPasteboard *)pasteboard {
	return @[@"com.tictactoe.gamepiece"];
}

- (nullable id)pasteboardPropertyListForType:(NSPasteboardType)type {
	if ([type isEqualToString:@"com.tictactoe.gamepiece"]) {
		return [NSKeyedArchiver archivedDataWithRootObject:self requiringSecureCoding:YES error:nil];
	}
	return nil;
}

#pragma mark - NSPasteboardReading

+ (NSArray<NSPasteboardType> *)readableTypesForPasteboard:(NSPasteboard *)pasteboard {
	return @[@"com.tictactoe.gamepiece"];
}

+ (NSPasteboardReadingOptions)readingOptionsForType:(NSPasteboardType)type pasteboard:(NSPasteboard *)pasteboard {
	if ([type isEqualToString:@"com.tictactoe.gamepiece"]) {
		return NSPasteboardReadingAsData;
	}
	return NSPasteboardReadingAsData;
}

- (instancetype)initWithPasteboardPropertyList:(id)propertyList ofType:(NSPasteboardType)type {
	if ([type isEqualToString:@"com.tictactoe.gamepiece"] && [propertyList isKindOfClass:[NSData class]]) {
		@try {
			GamePieceObjC *decodedObject = [NSKeyedUnarchiver unarchivedObjectOfClass:[GamePieceObjC class] fromData:(NSData *)propertyList error:nil];
			if (decodedObject) {
				return [self initWithPlayer:decodedObject.player sourceIndex:decodedObject.sourceIndex];
			}
		} @catch (NSException *exception) {
			NSLog(@"Fehler beim Dekodieren von GamePieceObjC: %@", exception.reason);
			return nil;
		}
	}

	return nil;
}

@end
