/* ----------------------------------------------------------------------------
Function: ASX_fnc_finishPoolWithdrawal

Description:
    Reports the result of a community pool item delivery.

Parameters:
    0: _entryID   : STRING - Pool entry identifier
    1: _requestID : STRING - Withdrawal transaction identifier
    2: _delivered : BOOL   - Whether delivery succeeded
    3: _object    : OBJECT - Delivered construction object

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_finishPoolWithdrawal";

if (!hasInterface) exitWith {false};

if (isRemoteExecuted && {
    isRemoteExecutedJIP || {remoteExecutedOwner != 2}
}) exitWith {false};

params [
    ["_entryID", "", [""]],
    ["_requestID", "", [""]],
    ["_delivered", false, [true]],
    ["_object", objNull, [objNull]]
];

// =============================================================
// VALIDATE DELIVERY STATE
// =============================================================

private _state = localNamespace getVariable ["ASX_pendingPoolDelivery", []];

if !(_state isEqualTo [_entryID, _requestID, "DELIVERING"]) exitWith {false};

// =============================================================
// UPDATE DELIVERY STATE
// =============================================================

_state = [
    _entryID,
    _requestID,
    "FINALIZING",
    _delivered,
    _object
];

localNamespace setVariable ["ASX_pendingPoolDelivery", _state];

// =============================================================
// SUBMIT DELIVERY RESULT
// =============================================================

[player, _entryID, _requestID, _delivered, _object] remoteExecCall ["ASX_fnc_completePoolWithdrawal", 2];

// =============================================================
// RETRY UNCONFIRMED COMPLETION
// =============================================================

[_state] spawn {
    params ["_deliveryState"];

    for "_attempt" from 1 to 4 do {

        sleep 2;

        if !((localNamespace getVariable ["ASX_pendingPoolDelivery", []]) isEqualTo _deliveryState) exitWith {};

        [
            player,
            _deliveryState select 0,
            _deliveryState select 1,
            _deliveryState select 3,
            _deliveryState select 4
        ] remoteExecCall ["ASX_fnc_completePoolWithdrawal", 2];
    };

    sleep 2;

    if ((localNamespace getVariable ["ASX_pendingPoolDelivery", []]) isEqualTo _deliveryState) then {

        ["Pool withdrawal awaiting server confirmation.", "WARN", "ECONOMY"] call ASX_fnc_log;
    };
};

true