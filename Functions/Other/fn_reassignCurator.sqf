/* ----------------------------------------------------------------------------
Function: BLWK_fnc_reassignCurator

Description:
	This function simply sends a message to the server to execute the function.

	It is executed from a briefing record in game that was added in the "BLWK_fnc_addDiaryEntries".
	And from the "onPlayerRespawn.sqf"

Parameters:
	0: _isManual : <BOOL> - Was this called from the diary entry (keeps hints from showing otherwise)
	1: _curatorObject : <OBJECT or STRING> - The curator object to reassign

Returns:
	NOTHING

Examples:
    (begin example)
		// show hint messages
		[true] call BLWK_fnc_reassignCurator;

    (end)

Author(s):
	Ansible2 // Cipher // comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_reassignCurator";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {};

if (isRemoteExecuted) exitWith {};

params [
    ["_isManual", false, [true]]
];

if !(call KISKA_fnc_isAdminOrHost) exitWith {

    if (_isManual) then {

        ["Only admins can be assigned curator."] call KISKA_fnc_errorNotification;
    };
};

// =============================================================
// REQUEST CURATOR ASSIGNMENT
// =============================================================

if (isServer) then {

    [player, _isManual] spawn ASX_fnc_requestCurator;

} else {

    [player, _isManual] remoteExec ["ASX_fnc_requestCurator", 2];

};

if (_isManual) then {

    ["Curator assignment requested."] call KISKA_fnc_notification;
};