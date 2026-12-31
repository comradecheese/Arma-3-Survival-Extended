#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_shop_adjustCommunityPoolLoop

Description:
	Starts the loop that keeps the community pool of objects and supports synced
	 across all players.

Parameters:
	0: _display : <DISPLAY> - The display the loop should reference

Returns:
	NOTHING

Examples:
    (begin example)

		[myShopDisplay] spawn BLWK_fnc_shop_adjustCommunityPoolLoop;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"

disableSerialization;
scriptName "BLWK_fnc_shop_adjustCommunityPoolLoop";

if (!canSuspend) exitWith {
    _this spawn BLWK_fnc_shop_adjustCommunityPoolLoop;
};

params [["_shopDisplay", displayNull, [displayNull]]];

if (isNull _shopDisplay) exitWith {};

private _tree = _shopDisplay displayCtrl BLWK_SHOP_POOL_TREE_IDC;

if (isNull _tree) exitWith {};

private _lastSnapshot = [];
private _firstRefresh = true;

// =============================================================
// COMMUNITY POOL REFRESH LOOP
// =============================================================

while {!isNull _shopDisplay && {!isNull _tree}} do {

    private _snapshot = +(missionNamespace getVariable ["ASX_poolSnapshot", []]);

    if (_firstRefresh || {!(_snapshot isEqualTo _lastSnapshot)}) then {

        isNil {

            // =============================================================
            // PRESERVE CURRENT SELECTION
            // =============================================================

            private _selectedPath = tvCurSel _tree;
            private _selectedID = "";

            if (count _selectedPath isEqualTo 2) then {
                _selectedID = _tree tvData _selectedPath;
            };

            private _newSelection = [];

            // =============================================================
            // REBUILD TREE CATEGORIES
            // =============================================================

            tvClear _tree;

            private _buildRoot = _tree tvAdd [[], "Objects"];
            private _supportRoot = _tree tvAdd [[], "Supports"];

            _tree tvSetData [[_buildRoot], "BUILD"];
            _tree tvSetData [[_supportRoot], "SUPPORT"];

            // =============================================================
            // POPULATE COMMUNITY POOL
            // =============================================================

            {
                _x params [
                    "_entryID",
                    "_itemType",
                    "_itemClass",
                    "_displayName",
                    "_price"
                ];

                private _root = switch (_itemType) do {
                    case "BUILD": {_buildRoot};
                    case "SUPPORT": {_supportRoot};
                    default {-1};
                };

                if (_root >= 0) then {

                    private _text = format ["%1 - %2", _price, _displayName];
                    private _row = _tree tvAdd [[_root], _text];
                    private _path = [_root, _row];

                    _tree tvSetData [_path, _entryID];
                    _tree tvSetTooltip [_path, _itemClass];
                    _tree tvSetValue [_path, _price];

                    if (_entryID isEqualTo _selectedID) then {
                        _newSelection = _path;
                    };
                };

            } forEach _snapshot;

            // =============================================================
            // RESTORE SELECTION
            // =============================================================

            tvExpandAll _tree;

            if !(_newSelection isEqualTo []) then {
                _tree tvSetCurSel _newSelection;
            } else {
                if (count _selectedPath > 0) then {
                    private _root = _selectedPath select 0;

                    if (_root in [_buildRoot, _supportRoot]) then {
                        _tree tvSetCurSel [_root];
                    };
                };
            };
        };

        _lastSnapshot = _snapshot;
        _firstRefresh = false;
    };

    sleep 0.5;
};
