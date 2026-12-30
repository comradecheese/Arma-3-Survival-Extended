/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveCommunityTransfer

Description:
    Processes the server's community transfer confirmation.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveCommunityTransfer";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_requestID", "", [""]],
    ["_direction", "", [""]],
    ["_amount", 0, [123]],
    ["_success", false, [true]],
    ["_message", "", [""]]
];

private _pending = localNamespace getVariable ["ASX_pendingCommunityTransfer", []];

if !(_pending isEqualTo [_requestID, _direction, _amount]) exitWith {false};

// =============================================================
// CLEAR PENDING TRANSACTION
// =============================================================

localNamespace setVariable ["ASX_pendingCommunityTransfer", []];

// =============================================================
// PROCESS SUCCESSFUL TRANSFER
// =============================================================

if (_success) then {

    if (_direction isEqualTo "WITHDRAW") then {
        [_amount] call BLWK_fnc_addPoints;
    };

    [_message] call KISKA_fnc_notification;

} else {

    // Restore points reserved for a rejected deposit
    if (_direction isEqualTo "DEPOSIT") then {
        [_amount] call BLWK_fnc_addPoints;
    };

    [_message] call KISKA_fnc_errorNotification;
};

// =============================================================
// LOG RESULT
// =============================================================

[format ["Community transfer confirmation: %1 | Success: %2 | Amount: %3.", _direction, _success, _amount], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true