#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_shop_purchaseForPool

Description:
	Activates when a purchase for pool button is pressed.

	It will then add it to the corresponding global array and call for netowrk sync
	 to ensure it shows up in the tree view for the community pool.

Parameters:
	0: _control : <CONTROL> - The control used to activate the function

Returns:
	NOTHING

Examples:
    (begin example)
		[myControl] call BLWK_fnc_shop_purchaseForPool;
    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"

disableSerialization;
params ["_control"];

// =============================================================
// IDENTIFY PURCHASE TYPE
// =============================================================

private _controlInfo = switch (ctrlIDC _control) do {
    case BLWK_SHOP_BUILD_PURCHASE_POOL_BUTT_IDC: {
        ["BUILD", BLWK_SHOP_BUILD_TREE_IDC]
    };

    case BLWK_SHOP_SUPP_PURCHASE_POOL_BUTT_IDC: {
        ["SUPPORT", BLWK_SHOP_SUPP_TREE_IDC]
    };

    default {[]};
};

if (_controlInfo isEqualTo []) exitWith {false};

_controlInfo params ["_itemType", "_treeIDC"];

private _tree = (ctrlParent _control) displayCtrl _treeIDC;
private _selectedPath = tvCurSel _tree;

// =============================================================
// VALIDATE SELECTION
// =============================================================

if (count _selectedPath < 2) exitWith {
    ["You do not have a valid selection made"] call KISKA_fnc_errorNotification;
    false
};

private _data = _tree tvData _selectedPath;
private _itemClass = "";

// =============================================================
// RESOLVE ITEM CLASS
// =============================================================

switch (_itemType) do {
    case "BUILD": {
        _itemClass = _data;
    };

    case "SUPPORT": {
        private _index = ([_data] call BIS_fnc_parseNumberSafe) select 0;

        if (_index >= 0 && {_index < count BLWK_supports_array} && {_index isEqualTo floor _index}) then {
            _itemClass = (BLWK_supports_array select _index) select 1;
        };
    };
};

if (_itemClass isEqualTo "") exitWith {
    ["Unable to identify the selected item"] call KISKA_fnc_errorNotification;
    false
};

// =============================================================
// SUBMIT PURCHASE
// =============================================================

["BUY", _itemType, _itemClass] call ASX_fnc_submitPoolAction;
