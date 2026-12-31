/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveBuildSale

Description:
    Processes confirmation of a completed construction sale.

Parameters:
    0: _saleID   : NUMBER - Unique sale identifier
    1: _uid      : STRING - Selling player's UID
    2: _objectID : STRING - Sold object's network ID
    3: _price    : NUMBER - Confirmed resale value

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveBuildSale";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_saleID", -1, [123]],
    ["_uid", "", [""]],
    ["_objectID", "", [""]],
    ["_price", -1, [123]]
];

if !([_saleID, false, true] call ASX_fnc_isValidPointAmount) exitWith {false};

if !([_price] call ASX_fnc_isValidPointAmount) exitWith {false};

if (getPlayerUID player != _uid) exitWith {false};

// =============================================================
// PREVENT DUPLICATE RECEIPTS
// =============================================================

private _receipts = localNamespace getVariable ["ASX_receivedBuildSales", createHashMap];

if (_saleID in _receipts) exitWith {false};

_receipts set [_saleID, true];

localNamespace setVariable ["ASX_receivedBuildSales", _receipts];

// =============================================================
// LEGACY BLWK PAYMENT
// =============================================================

if (_price > 0) then {
    [_price] call BLWK_fnc_addPoints;
};

// =============================================================
// CLEAN UP HELD OBJECT
// =============================================================

if !(isNil "BLWK_heldObject") then {

    if (isNull BLWK_heldObject || {netId BLWK_heldObject isEqualTo _objectID}) then {

        if !(isNil "BLWK_heldObjectActionIDs") then {
            call BLWK_fnc_removePickedUpObjectActions;
        };

        missionNamespace setVariable ["BLWK_heldObject", nil];
    };
};

// =============================================================
// NOTIFICATION
// =============================================================

[format ["Construction item sold for %1 points.", _price]] call KISKA_fnc_notification;

[format ["Received confirmation for construction sale %1.", _saleID], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true