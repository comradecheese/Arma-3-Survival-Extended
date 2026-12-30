/* ----------------------------------------------------------------------------
Function: ASX_fnc_receivePoolAction

Description:
    Processes a confirmed community item pool transaction.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receivePoolAction";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_action", "", [""]],
    ["_itemType", "", [""]],
    ["_target", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]],
    ["_success", false, [true]],
    ["_message", "", [""]]
];

private _pending = localNamespace getVariable ["ASX_pendingPoolAction", []];

if !(_pending isEqualTo [_action, _itemType, _target, _quote, _requestID]) exitWith {false};

// =============================================================
// CLEAR PENDING TRANSACTION
// =============================================================

localNamespace setVariable ["ASX_pendingPoolAction", []];

// =============================================================
// PROCESS RESULT
// =============================================================

if (_success) then {

    // Successful sale of a pooled item
    if (_action isEqualTo "SELL" && {_quote > 0}) then {
        [_quote] call BLWK_fnc_addPoints;
    };

    [_message] call KISKA_fnc_notification;

} else {

    // Refund reserved points following a rejected purchase
    if (_action isEqualTo "BUY" && {_quote > 0}) then {
        [_quote] call BLWK_fnc_addPoints;
    };

    [_message] call KISKA_fnc_errorNotification;
};

// =============================================================
// LOG RESULT
// =============================================================

[format ["Pool transaction %1 | Action: %2 | Success: %3.", _requestID, _action, _success], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true