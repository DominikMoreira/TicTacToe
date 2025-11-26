//
//  TimerModelCPP.cpp
//  TicTacToe
//
//  Created by Dominik Wunderlich on 26.11.25.
//

#include <iostream>
#include "TimerModelCPP.hpp"

TimerModelCPP::TimerModelCPP(int32_t startingSeconds) :
_startingSeconds(startingSeconds),
_isRunning(false),
_isTimeout(false),
_current(MyCppEnums::PlayerObject::X),
_xRemaining(startingSeconds),
_oRemaining(startingSeconds),
_delegate(nullptr)
{

}

#pragma mark - Setter / Getter
void TimerModelCPP::setDelegate(TimerModelCPPDelegate* delegate) {
	_delegate = delegate;
}

bool TimerModelCPP::isRunning() const {
	return _isRunning;
}

bool TimerModelCPP::isTimeout() const {
	return _isTimeout;
}

MyCppEnums::PlayerObject TimerModelCPP::current() const {
	return _current;
}

int32_t TimerModelCPP::xRemaining() const {
	return _xRemaining;
}

int32_t TimerModelCPP::oRemaining() const {
	return _oRemaining;
}

#pragma mark - Methods
void TimerModelCPP::startTimer(MyCppEnums::PlayerObject player) {
	if (_isRunning) return;
	_current = player;
	_isRunning = true;
	notifyDelegate();
}

//pause
void TimerModelCPP::pause() {
	if (!_isRunning) return;
	_isRunning = false;
	notifyDelegate();
}

//switchPlayer
void TimerModelCPP::switchPlayer() {
	_current = (_current == MyCppEnums::PlayerObject::X) ? MyCppEnums::PlayerObject::O : MyCppEnums::PlayerObject::X;
	notifyDelegate();
}

//reset
void TimerModelCPP::reset() {
	_isRunning = false;
	_xRemaining = _startingSeconds;
	_oRemaining = _startingSeconds;
	_current = MyCppEnums::PlayerObject::X;
	_isTimeout = false;
	notifyDelegate();
}

//timeout
void TimerModelCPP::timeout() {
	_isTimeout = true;
	_isRunning = false;
	notifyDelegate();
}

//tick
void TimerModelCPP::tick() {
	if (!_isRunning || _isTimeout) return;

	if (_current == MyCppEnums::PlayerObject::X) {
		if (_xRemaining > 0 ) {
			--_xRemaining;
		}
	} else {
		if (_oRemaining > 0 ) {
			--_oRemaining;
		}
	}

	if (_xRemaining == 0 || _oRemaining == 0 ) {
		timeout();
		return;
	}
	notifyDelegate();
}

//notifyDelegate
void TimerModelCPP::notifyDelegate() {
	if (_delegate) {
		_delegate->timerDidChangeState();
	}
}


