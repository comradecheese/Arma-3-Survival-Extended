/* ----------------------------------------------------------------------------
Function: ASX_fnc_submitCommunityTransfer

Description:
    Submits a community point deposit or withdrawal request.

Parameters:
    0: _direction : STRING - DEPOSIT or WITHDRAW
    1: _amount    : NUMBER - Points to transfer

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_submitCommunityTransfer";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface || {isNull player}) exitWith {false};

if (isRemoteExecuted) exitWith {false};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {false};

params [
    ["_direction", "", [""]],
    ["_amount", 0, [123]]
];

_direction = toUpper _direction;

if !(_direction in ["DEPOSIT", "WITHDRAW"]) exitWith {false};

if (!finite _amount) exitWith {false};

_amount = floor _amount;

if (_amount <= 0) exitWith {false};

// =============================================================
// CHECK PENDING TRANSFER
// =============================================================

private _pending = localNamespace getVariable ["ASX_pendingCommunityTransfer", []];

if !(_pending isEqualTo []) exitWith {

    _pending params ["_pendingID", "_pendingDirection", "_pendingAmount"];

    [player, _pendingDirection, _pendingAmount, _pendingID] remoteExecCall ["ASX_fnc_requestCommunityTransfer", 2];

    ["Previous transfer awaiting confirmation. Retrying..."] call KISKA_fnc_notification;

    false
};

// =============================================================
// PREPARE TRANSACTION
// =============================================================

isNil {

    private _currentPoints = missionNamespace getVariable ["BLWK_playerKillPoints", 0];

    if (_direction isEqualTo "DEPOSIT" && {_currentPoints < _amount}) exitWith {};

    // Reserve legacy personal points before making a deposit
    if (_direction isEqualTo "DEPOSIT" && {!([_amount] call BLWK_fnc_subtractPoints)}) exitWith {};

    private _sequence = (localNamespace getVariable ["ASX_communityTransferSequence", 0]) + 1;

    localNamespace setVariable ["ASX_communityTransferSequence", _sequence];

    private _requestID = format ["%1:%2:%3", clientOwner, floor (diag_tickTime * 1000), _sequence];

    _pending = [_requestID, _direction, _amount];

    localNamespace setVariable ["ASX_pendingCommunityTransfer", _pending];
};

if (_pending isEqualTo []) exitWith {
    ["You do not have enough points for this transfer."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// SUBMIT REQUEST
// =============================================================

_pending params ["_requestID", "_transferDirection", "_transferAmount"];

[player, _transferDirection, _transferAmount, _requestID] remoteExecCall ["ASX_fnc_requestCommunityTransfer", 2];

// =============================================================
// RETRY UNCONFIRMED REQUESTS
// =============================================================

[_pending] spawn {
    params ["_request"];

    _request params ["_requestID", "_direction", "_amount"];

    for "_attempt" from 1 to 4 do {
        sleep 2;

        if !((localNamespace getVariable ["ASX_pendingCommunityTransfer", []]) isEqualTo _request) exitWith {};

        [player, _direction, _amount, _requestID] remoteExecCall ["ASX_fnc_requestCommunityTransfer", 2];
    };

    sleep 2;

    if ((localNamespace getVariable ["ASX_pendingCommunityTransfer", []]) isEqualTo _request) then {
        ["Community transfer awaiting confirmation. Select transfer again to retry.", "WARN", "ECONOMY"] call ASX_fnc_log;

        ["Community transfer awaiting confirmation."] call KISKA_fnc_notification;
    };
};

true