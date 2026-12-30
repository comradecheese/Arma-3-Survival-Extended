/* ----------------------------------------------------------------------------
Function: BLWK_fnc_stdVehicleKilledEvent

Description:
	Executes the code in the standard enemy vehicles killed event
	 for adding points to players and markers.

	Executed from the event added by "BLWK_fnc_stdEnemyVehicles"

Parameters:
	0: _killedUnit : <OBJECT> - Object the event handler is assigned to
	1: _killer : <OBJECT> - Object that killed _killedUnit – contains unit itself in case of collisions (not used)
	2: _instigator : <OBJECT> - Person who pulled the trigger
	3: _useEffects : <BOOL> - same as useEffects in setDamage alt syntax (not used)
		

Returns:
	NOTHING

Examples:
    (begin example)

		_this call BLWK_fnc_stdVehicleKilledEvent;

    (end)

Author(s):
	Hilltop(Willtop) & omNomios,
	Modified by: Ansible2 // Cipher // comradecheese
---------------------------------------------------------------------------- */
params ["_killedUnit", "_killer", "_instigator", "_useEffects"];

if (!(isNull _instigator) && {isPlayer _instigator}) then {

    // ASX economy reward
    [_killedUnit, _instigator, "VEHICLE_KILL"] call ASX_fnc_recordCombatReward;

    // Original BLWK reward and hit marker
    [_killedUnit, true] remoteExecCall ["BLWK_fnc_handleKillEventPlayer", _instigator];
};