/* ----------------------------------------------------------------------------
Function: BLWK_fnc_itemReclaimer_addActions

Description:
	Add the actions for reclaiming items and accessing the inventory of the item
	 reclaimer.

	Executed from its onSold event added in the config "main build items.hpp"

Parameters:
	0: _reclaimerObject : <OBJECT> - The item reclaimer object

Returns:
	NOTHING

Examples:
    (begin example)
		[anObject] call BLWK_fnc_itemReclaimer_addActions;
    (end)

Author(s):
	Ansible2 // Cipher
	Modifed by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_itemReclaimer_addActions";

if (!hasInterface) exitWith {};

params ["_reclaimerObject"];

if (isNull _reclaimerObject) exitWith {
	["_reclaimerObject was null, exiting...",true] call KISKA_fnc_log;
	nil
};

// =============================================================
// VALIDATE ACTION REGISTRATION
// =============================================================

if (_reclaimerObject getVariable ["ASX_reclaimerActionsAdded", false]) exitWith {};

private _storageBox = _reclaimerObject getVariable ["BLWK_reclaimBox", objNull];

if (isNull _storageBox) exitWith {};

_reclaimerObject addAction [
	"Open Item Reclaimer Inventory",	// title
	{
		params ["_target", "_caller"];

		private _storageBox = _target getVariable ["BLWK_reclaimBox", objNull];

		if (isNull _storageBox) exitWith {
			["Item reclaimer inventory is not available."] call KISKA_fnc_errorNotification;
		};

		_caller action ["Gear", _storageBox];
	},
	nil,		// arguments
	200,		// priority
	true,		// showWindow
	true,		// hideOnUse
	"",			// shortcut
	"true", 	// condition
	3			// radius
];


[
	_reclaimerObject,
	"Reclaim Items",
	"\a3\ui_f_oldman\data\IGUI\Cfg\holdactions\refuel_ca.paa",
	"\a3\ui_f_oldman\data\IGUI\Cfg\holdactions\refuel_ca.paa",
	"_this distance _target < 3",
	"_caller distance _target < 3",
	{},
	{},
	{
		[_this select 0] call BLWK_fnc_itemReclaimer_reclaim;
	},
	{},
	[],
	1,
	200,
	false,
	false
] call BIS_fnc_holdActionAdd;

// =============================================================
// COMPLETE LOCAL REGISTRATION
// =============================================================

_reclaimerObject setVariable ["ASX_reclaimerActionsAdded", true, false];

nil
