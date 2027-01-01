/* ----------------------------------------------------------------------------
Function: ASX_fnc_waitForBuildOwnership

Description:
    Requests construction object ownership and waits for
    the locality transfer to complete.

Parameters:
    0: _object : OBJECT - Construction object

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_waitForBuildOwnership";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (isRemoteExecuted) exitWith {false};

params [
    ["_object", objNull, [objNull]]
];

if (isNull _object) exitWith {false};

if (local _object) exitWith {true};

if (!canSuspend) exitWith {false};

// =============================================================
// REQUEST OWNERSHIP
// =============================================================

hintSilent "Standby. Transferring object to your machine.";

private _deadline = diag_tickTime + 12;
private _nextRequest = 0;

waitUntil {

    if (isNull _object) exitWith {true};

    if (local _object) exitWith {true};

    if (diag_tickTime >= _deadline) exitWith {true};

    if (diag_tickTime >= _nextRequest) then {

        [player, _object] remoteExecCall ["ASX_fnc_requestBuildOwnership", 2];

        _nextRequest = diag_tickTime + 3;
    };

    sleep 0.1;

    false
};

// =============================================================
// VALIDATE RESULT
// =============================================================

if (isNull _object || {!local _object}) exitWith {

    ["Object ownership transfer failed."] call KISKA_fnc_errorNotification;

    false
};

hintSilent "The object is now local to you.";

true