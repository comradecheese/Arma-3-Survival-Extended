#include "..\..\Headers\Build Objects Properties Defines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_sellObject;

Description:
	Sells the selected object, adds the cost of it back into the player's pool

	Executed from "BLWK_fnc_addBuildableObjectActions" & "BLWK_fnc_addPickedUpObjectActions"

Parameters:
	0: _object : <OBJECT> - The object to sell

Returns:
	<BOOL> - True if object sold

Examples:
    (begin example)
		[myObject] call BLWK_fnc_sellObject;
    (end)

Author(s):
	Ansible2 // Cipher
Modified by: comradecheese
---------------------------------------------------------------------------- */
params [
    ["_object", objNull, [objNull]]
];

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface || {isNull _object}) exitWith {false};

if (_object isEqualTo (missionNamespace getVariable ["BLWK_mainCrate", objNull])) exitWith {false};

if (_object isEqualTo (missionNamespace getVariable ["BLWK_randomWeaponBox", objNull])) exitWith {false};

// =============================================================
// ASX CONSTRUCTION SALE
// =============================================================

private _onSoldCode = getText (missionConfigFile >> "BLWK_buildableItems" >> typeOf _object >> "onSold");

if (_onSoldCode isEqualTo "" || {typeOf _object isEqualTo "Land_GarbageContainer_open_F"}) exitWith {
    [player, _object] remoteExecCall ["ASX_fnc_requestBuildSale", 2];

    true
};

private _canSell = [_object] call BLWK_fnc_buildEvent_onSold;
if !(_canSell) exitWith {};

// check if someone is carrying the object
private _attachedToObject = attachedTo _object;
if !(isNull _attachedToObject) then {
	if (_attachedToObject isEqualTo player) then {
		missionNamespace setVariable ["BLWK_heldObject",nil];
	};

	detach _object;
	call BLWK_fnc_removePickedUpObjectActions;
};

private _price = (BLWK_buildableObjectsHash get (toLowerANSI (typeOf _object))) select PRICE;
[_price] call BLWK_fnc_addPoints;

deleteVehicle _object;


true