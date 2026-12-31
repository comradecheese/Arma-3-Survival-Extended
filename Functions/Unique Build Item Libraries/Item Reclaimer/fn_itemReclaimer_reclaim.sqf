/* ----------------------------------------------------------------------------
Function: BLWK_fnc_itemReclaimer_reclaim

Description:
	Initializes the item reclaimer object.

	Executed from its reclaim action added in "BLWK_fnc_itemReclaimer_addActions"

Parameters:
	0: _reclaimerObject : <OBJECT> - The item reclaimer object

Returns:
	NOTHING

Examples:
    (begin example)
		[anObject] call BLWK_fnc_itemReclaimer_reclaim;
    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_itemReclaimer_reclaim";

if (!hasInterface) exitWith {false};

params [
    ["_reclaimerObject", objNull, [objNull]]
];

if (isNull _reclaimerObject) exitWith {false};

[player, _reclaimerObject] remoteExecCall [
    "ASX_fnc_requestItemReclaim",
    2
];

true
