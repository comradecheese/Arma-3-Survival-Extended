#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_shop_sellFromPoolButtonEvent

Description:
	Takes the selected index and extracts it from the list.
	Then provides the value of the item to the player's points.

Parameters:
	0: _control : <CONTROL> - The control used to activate the function

Returns:
	NOTHING

Examples:
    (begin example)

		[myControl] call BLWK_fnc_shop_sellFromPoolButtonEvent;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"

disableSerialization;
params ["_control"];

// =============================================================
// VALIDATE SELECTION
// =============================================================

private _display = ctrlParent _control;
private _tree = _display displayCtrl BLWK_SHOP_POOL_TREE_IDC;
private _selectedPath = tvCurSel _tree;

if (count _selectedPath != 2) exitWith {
    ["You do not have a valid selection made"] call KISKA_fnc_errorNotification;
    false
};

// =============================================================
// IDENTIFY POOL ENTRY
// =============================================================

private _categoryPath = [_selectedPath select 0];
private _itemType = _tree tvData _categoryPath;
private _entryID = _tree tvData _selectedPath;

if !(_itemType in ["BUILD", "SUPPORT"]) exitWith {false};
if (_entryID isEqualTo "") exitWith {false};

// =============================================================
// SUBMIT SALE
// =============================================================

["SELL", _itemType, _entryID] call ASX_fnc_submitPoolAction;
