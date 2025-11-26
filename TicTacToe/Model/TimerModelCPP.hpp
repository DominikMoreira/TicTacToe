//
//  TimerModelCPP.hpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 26.11.25.
//

#ifndef TimerModelCPP_hpp
#define TimerModelCPP_hpp

#include <stdio.h>
#include "SharedEnumsCPP.hpp"

class TimerModelCPPDelegate {
public:
	virtual ~TimerModelCPPDelegate() = default;
	virtual void timerDidChangeState() = 0;
};

class TimerModelCPP {
public:
	explicit TimerModelCPP(int32_t startingSeconds = 60);

	void setDelegate(TimerModelCPPDelegate* delegate);

	bool isRunning() const;
	bool isTimeout() const;
	MyCppEnums::PlayerObject current() const;
	int32_t xRemaining() const;
	int32_t oRemaining() const;

	void startTimer(MyCppEnums::PlayerObject player);
	void pause();
	void switchPlayer();
	void reset();
	void timeout();
	void tick(); // "tick" called by obj-c (armTimer)

private:
	void notifyDelegate();

	int32_t _startingSeconds;
	bool _isRunning;
	bool _isTimeout;
	MyCppEnums::PlayerObject _current;
	int32_t _xRemaining;
	int32_t _oRemaining;
	TimerModelCPPDelegate* _delegate;
};

#endif /* TimerModelCPP_hpp */
