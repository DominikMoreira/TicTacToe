//
//  TimerModelObjC.m
//  TicTacToe
//
//  Created by Dominik Wunderlich on 21.10.25.
//

#import "TimerModelObjC.h"
#import "TimerModelCPP.hpp"

NS_ASSUME_NONNULL_BEGIN

#pragma mark - C++ Delegate Bridge
class TimerCPPToObjCDelegate : public TimerModelCPPDelegate {
public:
	__weak TimerModelObjC* objcOwner;

	explicit TimerCPPToObjCDelegate(TimerModelObjC* owner) : objcOwner(owner) {}

	void timerDidChangeState() override;
};

#pragma mark - Class Extension for Private Properties
// private vars in its own class extension
@interface TimerModelObjC (){
	// private instance vars
	NSInteger _startingSeconds;
	NSTimeInterval _tickInterval;
	NSTimer *_timer;
	TimerModelCPP *_cppModel;
	TimerCPPToObjCDelegate *_cppDelegate;
}

@property (nonatomic) BOOL isRunning;
@property (nonatomic) BOOL isTimeout;
@property (nonatomic) PlayerObject current;
@property (nonatomic) NSInteger xRemaining;
@property (nonatomic) NSInteger oRemaining;

// private methods
- (void)armTimer;
- (void)updateFromCppState;
@end

#pragma mark - Implementation
@implementation TimerModelObjC
@synthesize delegate;

- (instancetype)init {
	self = [super init];
	if (self) {
		_startingSeconds = 60;
		_tickInterval = 1.0;

		_cppModel = new TimerModelCPP((int32_t)_startingSeconds);
		_cppDelegate = new TimerCPPToObjCDelegate(self);
		_cppModel->setDelegate(_cppDelegate);

		[self updateFromCppState];
	}
	return self;
}

- (void)dealloc {
	[_timer invalidate];
	_timer = nil;
	delete _cppModel;
	_cppModel = nullptr;
	delete _cppDelegate;
	_cppDelegate = nullptr;
}

#pragma mark - TimerModelProtocol

- (void)startTimer:(PlayerObject)player {
	if (self.isRunning) return;

	MyCppEnums::PlayerObject cppPlayer = (player == PlayerObjectX) ? MyCppEnums::PlayerObject::X : MyCppEnums::PlayerObject::O;
	_cppModel->startTimer(cppPlayer);

	[self armTimer];
	[self updateFromCppState];
	[self.delegate timerDidChangeState:self];
}

- (void)pause {
	if (!self.isRunning) return;

	_cppModel->pause();
	self.isRunning = NO;

	[_timer invalidate];
	_timer = nil;

	[self updateFromCppState];
	[self.delegate timerDidChangeState:self];
}

- (void)switchPlayer {
	_cppModel->switchPlayer();
	[self updateFromCppState];
	[self.delegate timerDidChangeState:self];
}

- (void)reset{
	[self pause];
	_cppModel->reset();
	[self updateFromCppState];
	[self.delegate timerDidChangeState:self];
}

- (void)timeout {
	_cppModel->timeout();
	[self updateFromCppState];
	[self.delegate timerDidChangeState:self];
}

#pragma mark - Private Methods

- (void)armTimer {
	__weak typeof(self) weakSelf = self;
	_timer = [NSTimer scheduledTimerWithTimeInterval:_tickInterval
											  repeats:YES
												block:^(NSTimer * _Nonnull timer) {
		__strong typeof(weakSelf) strongSelf = weakSelf;
		if (!strongSelf) return;

		strongSelf->_cppModel->tick();
		[strongSelf updateFromCppState];
		[strongSelf.delegate timerDidChangeState:strongSelf];
	}];

	_timer.tolerance = 0.05;
	[[NSRunLoop currentRunLoop] addTimer:_timer forMode:NSRunLoopCommonModes];
	self.isRunning = YES;
}

- (void)updateFromCppState {
	self.isRunning = _cppModel->isRunning();
	self.isTimeout = _cppModel->isTimeout();
	self.xRemaining = _cppModel->xRemaining();
	self.oRemaining = _cppModel->oRemaining();

	MyCppEnums::PlayerObject cppCurrent = _cppModel->current();
	self.current = (cppCurrent == MyCppEnums::PlayerObject::X) ? PlayerObjectX : PlayerObjectO;
}

void TimerCPPToObjCDelegate::timerDidChangeState() {
	TimerModelObjC* owner = objcOwner;
	if (owner) {
		[owner updateFromCppState];
		if (owner->delegate) {
			[owner->delegate timerDidChangeState:owner];
		}
	}
}

@end

NS_ASSUME_NONNULL_END
