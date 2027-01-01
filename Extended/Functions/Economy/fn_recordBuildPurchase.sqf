#include "..\..\..\Headers\Build Objects Properties Defines.hpp"

/* ----------------------------------------------------------------------------
Function: ASX_fnc_recordBuildPurchase

Description:
    Records a completed construction purchase in the ASX
    economy ledger.

Parameters:
    0: _unit   : OBJECT - Purchasing player
    1: _object : OBJECT - Purchased construction object

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_recordBuildPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (canSuspend) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_object", objNull, [objNull]],
    ["_free", false, [true]]
];

if (isNull _unit || {isNull _object}) exitWith {false};

if (!isPlayer _unit) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {false};

if ((owner _unit) != _sender) exitWith {false};

if ((owner _object) != _sender) exitWith {
    ["Construction purchase rejected: object ownership mismatch.", "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// RETRIEVE SERVER PRICE
// =============================================================

private _className = toLowerANSI (typeOf _object);

private _properties = BLWK_buildableObjectsHash getOrDefault [_className, []];

if (_properties isEqualTo []) exitWith {
    ["Construction purchase rejected: unknown object class.", "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

private _price = _properties select PRICE;

if !(_price isEqualType 0) exitWith {false};

if (!finite _price) exitWith {false};

if (_price < 0) exitWith {false};

// =============================================================
// PREVENT DUPLICATE PROCESSING
// =============================================================

if (_object getVariable ["ASX_buildPurchaseProcessed", false]) exitWith {false};

// =============================================================
// RETRIEVE PLAYER ACCOUNT
// =============================================================

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

private _accounts = localNamespace getVariable "ASX_playerAccounts";

private _account = _accounts getOrDefault [
    _uid,
    createHashMapFromArray [
        ["balance", missionNamespace getVariable ["BLWK_startingKillPoints", 0]],
        ["totalEarned", 0],
        ["totalSpent", 0]
    ],
    true
];

// =============================================================
// VALIDATE BALANCE
// =============================================================

private _previousBalance = _account get "balance";

if (_free || {_price isEqualTo 0}) exitWith {

    _object setVariable ["ASX_buildPurchaseProcessed", true];

    private _registeredObjects = localNamespace getVariable ["ASX_transferableBuildObjects", []];

    _registeredObjects pushBackUnique _object;

    localNamespace setVariable ["ASX_transferableBuildObjects", _registeredObjects];

    _object setVariable ["ASX_buildPurchaseDebited", false];

    true
};

if (_previousBalance < _price) exitWith {
    [format ["ASX construction expenditure not recorded for %1. Required: %2 | Balance: %3.", name _unit, _price, _previousBalance], "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// DEBIT ACCOUNT
// =============================================================

private _newBalance = _previousBalance - _price;

_account set ["balance", _newBalance];

_account set ["totalSpent", (_account get "totalSpent") + _price];

_object setVariable ["ASX_buildPurchaseProcessed", true];

private _registeredObjects = localNamespace getVariable ["ASX_transferableBuildObjects", []];

_registeredObjects pushBackUnique _object;

localNamespace setVariable ["ASX_transferableBuildObjects", _registeredObjects];

_object setVariable ["ASX_buildPurchaseDebited", true];

[
    _uid,
    "BUILD_PURCHASE",
    netId _object,
    "COMMITTED",
    -_price,
    0,
    _className
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SYNCHRONISE BALANCE
// =============================================================

private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

[_newBalance, _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];

// =============================================================
// LOG TRANSACTION
// =============================================================

[format ["Debited %1 points from %2. Reason: BUILD_PURCHASE (%3). Balance: %4 -> %5.", _price, name _unit, _className, _previousBalance, _newBalance], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true