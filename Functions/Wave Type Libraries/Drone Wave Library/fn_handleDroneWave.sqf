/* ----------------------------------------------------------------------------
Function: BLWK_fnc_handleDroneWave

Description:
	This is simply an alias for the below functions. It is used to exec
	 both on whomever the AI handler is without using multiple remoteExecs

	Executed from "BLWK_fnc_decideWaveType"

Parameters:
	NONE

Returns:
	NOTHING

Examples:
    (begin example)

		call BLWK_fnc_handleDroneWave;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_handleDroneWave";

if (!isServer) exitWith {};

if (isRemoteExecuted) exitWith {};

// =============================================================
// INITIALISE DRONE WAVE
// =============================================================

missionNamespace setVariable ["BLWK_allDronesCreated", false];

// =============================================================
// SPAWN STANDARD INFANTRY
// =============================================================

if (BLWK_theAIHandlerOwnerID isEqualTo 2) then {

    call BLWK_fnc_createStdWaveInfantry;

} else {

    [] remoteExec ["BLWK_fnc_createStdWaveInfantry", BLWK_theAIHandlerOwnerID];
};

// =============================================================
// SPAWN SERVER-LOCAL DRONES
// =============================================================

[] spawn BLWK_fnc_createDroneWave;