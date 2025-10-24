//
//  TimerModelObjC.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 21.10.25.
//

#import "TimerModelObjC.h"

NS_ASSUME_NONNULL_BEGIN

#pragma mark - Class Extension for Private Properties
// private vars in its own class extension
@interface TimerModelObjC (){
	// private instance vars
	NSInteger _startingSeconds;
	NSTimeInterval _tick;
	NSTimer *_timer;
}

@property (nonatomic) BOOL isRunning;
@property (nonatomic) BOOL isTimeout;
@property (nonatomic) PlayerObject current;
@property (nonatomic) NSInteger xRemaining;
@property (nonatomic) NSInteger oRemaining;

// private methods
- (void)armTimer;
@end

#pragma mark - Implementation
@implementation TimerModelObjC
@synthesize delegate;

- (instancetype)init {
	self = [super init];
	if (self) {
		_startingSeconds = 10;
		_tick = 1.0;
		[self reset];
	}
	return self;
}

// Cleanup method if object is deleted
- (void)dealloc {
	[_timer invalidate];
}

#pragma mark - Public Methods

- (void)startTimer:(PlayerObject)player {
	if (self.isRunning) return;

	self.current = player;
	self.isRunning = YES;

	[self armTimer];
	[self.delegate timerDidChangeState:self];
}

- (void)pause {
	if (!self.isRunning) return;
	self.isRunning = NO;
	_timer = nil;
	[_timer invalidate];
	[self.delegate timerDidChangeState:self];
}

- (void)switchPlayer {
	if (self.current == PlayerObjectX) {
		self.current = PlayerObjectO;
	} else {
		self.current = PlayerObjectX;
	}
	[self.delegate timerDidChangeState:self];
}

- (void)reset{
	[self pause];

	self.xRemaining = _startingSeconds;
	self.oRemaining = _startingSeconds;
	self.current = PlayerObjectX;
	self.isTimeout = NO;

	[self.delegate timerDidChangeState:self];
}

- (void)timeout {
	self.isTimeout = YES;
	[self.delegate timerDidChangeState:self];
}

#pragma mark - Private Methods

- (void)armTimer {
	__weak typeof(self) weakSelf = self;
	_timer = [NSTimer scheduledTimerWithTimeInterval:_tick repeats:YES block:^(NSTimer * _Nonnull timer) {
		__strong typeof(weakSelf) strongSelf = weakSelf;
		if (!strongSelf) return;

		// Logik: Zeit herunterzählen
		if (strongSelf.current == PlayerObjectX) {
			strongSelf.xRemaining = MAX(0, strongSelf.xRemaining - 1);
		} else {
			strongSelf.oRemaining = MAX(0, strongSelf.oRemaining - 1);
		}

		// Timeout-Prüfung
		if (strongSelf.xRemaining == 0 || strongSelf.oRemaining == 0) {
			[strongSelf timeout];
			[strongSelf pause];
			return; // Beenden, da der Timer gestoppt wurde.
		}

		// WICHTIG: Nach JEDEM Tick den Zustand berichten, damit die UI sich aktualisiert.
		[strongSelf.delegate timerDidChangeState:strongSelf];
	}];
	_timer.tolerance = 0.05;
	[[NSRunLoop currentRunLoop] addTimer:_timer forMode:NSRunLoopCommonModes];
}
@end

NS_ASSUME_NONNULL_END
