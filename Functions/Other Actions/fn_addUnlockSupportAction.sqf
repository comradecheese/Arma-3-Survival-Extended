/* ----------------------------------------------------------------------------
Function: BLWK_fnc_addUnlockSupportAction

Description:
	Adds the action to unlock The Crate support menu to a sattelite dish

	Executed from "BLWK_fnc_spawnLoot"

Parameters:
	0: _satelliteDish : <OBJECT> - The dish to add the action to

Returns:
	NOTHING

Examples:
    (begin example)

		[mySatDish] call BLWK_fnc_addUnlockSupportAction;

    (end)

Author(s):
	Hilltop(Willtop) & omNomios,
	Modified by: Ansible2 // Cipher // comradecheese
---------------------------------------------------------------------------- */
if (!hasInterface) exitWith {};

params ["_satelliteDish"];

if (isNull _satelliteDish) exitWith {};

// CIPHER COMMENT: may be a dirty edit, but don't really want anything else on this...
removeAllActions _satelliteDish;

_satelliteDish addAction [ 
	"<t color='#ff00ff'>-- Unlock Support Menu --</t>",  
	{
		params ["_target", "_caller"];

		[_caller, _target, "SUPPORT_DISH"] remoteExecCall ["ASX_fnc_requestLootReward", 2];
	}, 
	nil, 
	1,  
	true,  
	false,  
	"", 
	"", 
	2.5 
];