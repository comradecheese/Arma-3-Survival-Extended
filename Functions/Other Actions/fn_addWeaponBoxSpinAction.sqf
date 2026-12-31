/* ----------------------------------------------------------------------------
Function: BLWK_fnc_addWeaponBoxSpinAction

Description:
	Adds the action to the weapon box to... spin it... imagine that...

	Executed from "BLWK_fnc_spawnLoot"

Parameters:
	0: _randomWeaponBox : <OBJECT> - The box to add the action to

Returns:
	NOTHING

Examples:
    (begin example)

		[myBox] call BLWK_fnc_addWeaponBoxSpinAction;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */

scriptName "BLWK_fnc_addWeaponBoxSpinAction";

if (!hasInterface) exitWith {};

params [
    ["_randomWeaponBox", objNull, [objNull]]
];

if (isNull _randomWeaponBox) exitWith {};

// =============================================================
// RETRIEVE PRICE
// =============================================================

private _price = getNumber (missionConfigFile >> "ASX_Settings" >> "weaponBoxSpinCost");

// =============================================================
// ADD INTERACTION
// =============================================================

_randomWeaponBox addAction [
    format ["<t color='#FF0000'>-- Spin The Box %1 --</t>", _price],
    {
        ["WEAPON_BOX"] call ASX_fnc_submitServicePurchase;
    },
    nil,
    100,
    true,
    false,
    "",
    "!(missionNamespace getVariable ['BLWK_randomWeaponBoxInUse', false])",
    2.5
];
