/* ----------------------------------------------------------------------------
Function: BLWK_fnc_itemReclaimer_init

Description:
	Initializes the item reclaimer object.

	Executed from its onPurchasedPostFix event added in the config "main build items.hpp"

Parameters:
	0: _reclaimerObject : <OBJECT> - The item reclaimer object

Returns:
	NOTHING

Examples:
    (begin example)
		[anObject] call BLWK_fnc_itemReclaimer_init;
    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_itemReclaimer_init";

if (!hasInterface) exitWith {false};

params [
    ["_reclaimerObject", objNull, [objNull]]
];

if (isNull _reclaimerObject) exitWith {false};

[player, _reclaimerObject] remoteExecCall [
    "ASX_fnc_registerItemReclaimer",
    2
];

true