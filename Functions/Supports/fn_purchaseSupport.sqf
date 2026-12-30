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

if (!hasInterface || {isNull player}) exitWith {false};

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

if (!_free && {!(missionNamespace getVariable ["BLWK_supportDishFound", false])}) exitWith {
    ["Support purchases have not been unlocked."] call KISKA_fnc_errorNotification;

    false
};

(_supports select _selectedIndex) params [
    "_price",
    "_itemClass"
];

if !(_price isEqualType 0) exitWith {false};

if (!finite _price || {_price < 0}) exitWith {false};

// =============================================================
// PROCESS PURCHASE
// =============================================================

private _success = false;
private _failureMessage = "";

isNil {

    private _menuCountBefore = count (player getVariable ["BIS_fnc_addCommMenuItem_menu", []]);

    // Check communication menu capacity
    if (_menuCountBefore >= 10) exitWith {
        _failureMessage = "You already have the maximum number of supports.";
    };

    // Validate available points
    private _currentPoints = missionNamespace getVariable ["BLWK_playerKillPoints", 0];

    if (!_free && {_currentPoints < _price}) exitWith {
        _failureMessage = "You do not have enough points for this support.";
    };

    // Deduct legacy points
    if (!_free && {_price > 0} && {!([_price] call BLWK_fnc_subtractPoints)}) exitWith {
        _failureMessage = "Support payment failed.";
    };

    // Add support to the communication menu
    [player, _itemClass] call BIS_fnc_addCommMenuItem;

    private _menuCountAfter = count (player getVariable ["BIS_fnc_addCommMenuItem_menu", []]);

    // Refund if the support was not added
    if (_menuCountAfter <= _menuCountBefore) exitWith {

        if (!_free && {_price > 0}) then {
            [_price] call BLWK_fnc_addPoints;
        };

        _failureMessage = "Failed to add support to the communication menu.";
    };

    _success = true;
};

if (!_success) exitWith {
    [_failureMessage] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// RECORD ASX EXPENDITURE
// =============================================================

if (!_free && {_price > 0}) then {

    private _sequence = (localNamespace getVariable ["ASX_supportPurchaseSequence", 0]) + 1;

    localNamespace setVariable ["ASX_supportPurchaseSequence", _sequence];

    private _purchaseID = format [
        "%1:%2:%3",
        clientOwner,
        floor (diag_tickTime * 1000),
        _sequence
    ];

    private _request = [player, _itemClass, _purchaseID];

    localNamespace setVariable ["ASX_lastSupportPurchase", _request];

    _request remoteExecCall ["ASX_fnc_recordSupportPurchase", 2];
};

true