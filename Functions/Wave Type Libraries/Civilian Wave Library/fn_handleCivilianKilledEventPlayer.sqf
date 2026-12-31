/* ----------------------------------------------------------------------------
Function: BLWK_fnc_handleCivilianKilledEventPlayer

Description:
	Docks players points and plays a sound informing them of a killed civilian.
	
	Executed from "BLWK_fnc_killedCivilianEvent".

Parameters:
	0: _killedUnit : <OBJECT> - The unit killed by the player

Returns:
	NOTHING

Examples:
    (begin example)

		[_killedUnit] remoteExecCall ["BLWK_fnc_handleCivilianKilledEventPlayer",_instigator];

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_handleCivilianKilledEventPlayer";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_killedUnit", objNull, [objNull]],
    ["_penaltyID", -1, [123]],
    ["_uid", "", [""]],
    ["_amount", -1, [123]]
];

if (_penaltyID <= 0) exitWith {false};

if (!finite _amount || {_amount < 0}) exitWith {false};

if (getPlayerUID player != _uid) exitWith {false};

// =============================================================
// PREVENT DUPLICATE PENALTIES
// =============================================================

private _receipts = localNamespace getVariable ["ASX_receivedCivilianPenalties", createHashMap];

if (_penaltyID in _receipts) exitWith {false};

_receipts set [_penaltyID, true];

localNamespace setVariable ["ASX_receivedCivilianPenalties", _receipts];

// =============================================================
// DEDUCT LEGACY POINTS
// =============================================================

if (_amount > 0) then {
    [_amount] call BLWK_fnc_subtractPoints;
};

// =============================================================
// DISPLAY PENALTY
// =============================================================

if (!isNull _killedUnit) then {

    [_killedUnit, -_amount, true] call BLWK_fnc_createHitMarker;
};

playSound "alarm";

[format ["Civilian casualty. Penalty: %1 points.", _amount]] call KISKA_fnc_errorNotification;

// =============================================================
// LOG CONFIRMATION
// =============================================================

[format ["Received civilian penalty %1 | Amount: %2.", _penaltyID, _amount], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true