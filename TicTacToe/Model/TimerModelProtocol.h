//
//  TimerModelProtocol.h
//  TicTacToe
//
//  Created by Dominik Wunderlich on 22.10.25.
//

#ifndef TimerModelProtocol_h
#define TimerModelProtocol_h

@protocol TimerModelProtocol;
@protocol TimerModelDelegate;

@protocol TimerModelProtocol <NSObject>
// Der Manager (Delegate), der Berichte erhält.
// 'weak' ist essenziell, um Speicherlecks zu vermeiden.
@property (nonatomic, weak, nullable) id<TimerModelDelegate> delegate;

@property (nonatomic, readonly) BOOL isRunning;
@property (nonatomic, readonly) BOOL isTimeout;
@property (nonatomic, readonly) PlayerObject current;
@property (nonatomic, readonly) NSInteger xRemaining;
@property (nonatomic, readonly) NSInteger oRemaining;

- (void)startTimer:(PlayerObject)player;
- (void)pause;
- (void)switchPlayer;
- (void)reset;
- (void)timeout;

@end

// Das Protokoll für den Manager (Delegate).
// Es definiert, welche Berichte er empfangen kann.
@protocol TimerModelDelegate <NSObject>
// Diese Methode wird aufgerufen, wann immer sich der Zustand des Timers ändert.
// nonnull stellt sicher, dass der übergebene Timer nicht nil sein kann.
- (void)timerDidChangeState:(nonnull id<TimerModelProtocol>)timer;
@end

#endif /* TimerModelProtocol_h */
