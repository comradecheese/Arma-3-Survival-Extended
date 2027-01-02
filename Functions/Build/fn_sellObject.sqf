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
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_sellObject

Description:
    Submits a construction sale request to the
    authoritative server economy.

Parameters:
    0: _object : OBJECT - Construction object to sell

Returns:
    BOOL - Whether the request was submitted

Author(s):
    Ansible2 // Cipher
    Modified by: comradecheese
---------------------------------------------------------------------------- */

scriptName "BLWK_fnc_sellObject";

// =============================================================
// VALIDATION
// =============================================================

params [
    ["_object", objNull, [objNull]]
];

if (!hasInterface || {isNull _object}) exitWith {false};

if (isNull player || {!alive player}) exitWith {false};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {false};

if (_object isEqualTo (missionNamespace getVariable ["BLWK_mainCrate", objNull])) exitWith {false};

if (_object isEqualTo (missionNamespace getVariable ["BLWK_randomWeaponBox", objNull])) exitWith {false};

// =============================================================
// RESTRICTED CONSTRUCTION ITEMS
// =============================================================

if (toLowerANSI (typeOf _object) isEqualTo "c_idap_supplycrate_f") exitWith {

    ["Shops cannot be sold."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// SUBMIT CONSTRUCTION SALE
// =============================================================

[player, _object] remoteExecCall ["ASX_fnc_requestBuildSale", 2];

true