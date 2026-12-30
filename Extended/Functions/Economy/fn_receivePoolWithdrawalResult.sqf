/* ----------------------------------------------------------------------------
Function: ASX_fnc_receivePoolWithdrawalResult

Description:
    Receives final confirmation of a pool withdrawal.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receivePoolWithdrawalResult";

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_entryID", "", [""]],
    ["_requestID", "", [""]],
    ["_delivered", false, [true]]
];

private _state = localNamespace getVariable ["ASX_pendingPoolDelivery", []];

if (count _state != 5) exitWith {false};

if !((_state select [0, 4]) isEqualTo [_entryID, _requestID, "FINALIZING", _delivered]) exitWith {false};

// =============================================================
// CLEAR DELIVERY STATE
// =============================================================

localNamespace setVariable ["ASX_pendingPoolDelivery", []];

// =============================================================
// NOTIFICATION
// =============================================================

if (_delivered) then {

    ["Community item withdrawn successfully."] call KISKA_fnc_notification;

} else {

    ["Withdrawal failed. Item returned to the community pool."] call KISKA_fnc_errorNotification;
};

true