/* ----------------------------------------------------------------------------
Function: BLWK_fnc_addStdEnemyManEHs

Description:
	Executes the addEventhandler to all machines for a standard units events.

	Executed from "BLWK_fnc_stdEnemyManCreateCode"

Parameters:
	0: _unit : <OBJECT> - The unit to add the events to

Returns:
	NOTHING

Examples:
    (begin example)

		[aUnit] call BLWK_fnc_addStdEnemyManEHs;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
#define SCRIPT_NAME "BLWK_fnc_addStdEnemyManEHs"
scriptName SCRIPT_NAME;

params ["_unit"];

if !(local _unit) exitWith {
	[["Tried to add events to ",_unit," but they are not local. Exiting..."],true] call KISKA_fnc_log;
	false
};

// =============================================================
// COMBAT REWARD EVENTS
// =============================================================

private _hitEvent = {

    if (!isServer) exitWith {};

    _this call BLWK_fnc_stdEnemyHitEventLocal;
};

private _killEvent = {

    if (!isServer) exitWith {};

    params ["_killedUnit", "_killer", "_instigator"];

    [_killedUnit, _instigator, "INFANTRY_KILL"] call ASX_fnc_recordCombatReward;
};

if (isMultiplayer) then {

    _unit addMPEventHandler ["MPHit", _hitEvent];

    _unit addMPEventHandler ["MPKilled", _killEvent];

} else {

    _unit addEventHandler ["Hit", _hitEvent];

    _unit addEventHandler ["Killed", _killEvent];
};

// =============================================================
// LOCAL AI MANAGEMENT EVENTS
// =============================================================

_unit addEventHandler ["Killed", {

    _this call BLWK_fnc_stdEnemyKilledEvent;
}];


true