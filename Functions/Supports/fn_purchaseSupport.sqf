/* ----------------------------------------------------------------------------
Function: BLWK_fnc_purchaseSupport

Description:
	Creates the object purchased from The Crate 

	Executed from "theCrateShopGUI.hpp" under the "theCrateShopDialogsupportButton" class

Parameters:
	0: _selectedIndex : <NUMBER> - The index of the item in BLWK_supports_array
	1: _free : <BOOL> - Is this item free or not?

Returns:
	BOOL

Examples:
    (begin example)

		[0] call BLWK_fnc_purchaseSupport;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_purchaseSupport";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface || {isNull player} || {!alive player}) exitWith {false};

params [
    ["_selectedIndex", -1, [123]],
    ["_free", false, [true]]
];

private _supports = missionNamespace getVariable ["BLWK_supports_array", []];

if (!finite _selectedIndex) exitWith {false};

if (_selectedIndex != floor _selectedIndex) exitWith {false};

if (_selectedIndex < 0 || {_selectedIndex >= count _supports}) exitWith {

    ["Invalid support selection."] call KISKA_fnc_errorNotification;

    false
};

(_supports select _selectedIndex) params ["_price", "_itemClass"];

if !([_price] call ASX_fnc_isValidPointAmount) exitWith {false};

// =============================================================
// PERSONAL SUPPORT PURCHASE
// =============================================================

if (!_free) exitWith {

    if !(missionNamespace getVariable ["BLWK_supportDishFound", false]) exitWith {

        ["Support purchases have not been unlocked."] call KISKA_fnc_errorNotification;

        false
    };

    [_itemClass, _price] call ASX_fnc_submitSupportPurchase;
};

// =============================================================
// SERVER-APPROVED DELIVERY
// =============================================================

if (!isRemoteExecuted || {isRemoteExecutedJIP} || {remoteExecutedOwner != 2}) exitWith {false};

private _success = false;

isNil {

    private _menuCountBefore = count (player getVariable ["BIS_fnc_addCommMenuItem_menu", []]);

    if (_menuCountBefore >= 10) exitWith {

        ["You already have the maximum number of supports."] call KISKA_fnc_errorNotification;
    };

    [player, _itemClass] call BIS_fnc_addCommMenuItem;

    private _menuCountAfter = count (player getVariable ["BIS_fnc_addCommMenuItem_menu", []]);

    _success = _menuCountAfter > _menuCountBefore;
};

_success