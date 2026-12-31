/* ----------------------------------------------------------------------------
Function: ASX_fnc_recordSupportPurchase

Description:
    Records a completed support purchase in the ASX economy
    ledger using the server's support catalogue.

Parameters:
    0: _unit       : OBJECT - Purchasing player
    1: _itemClass  : STRING - Support class
    2: _purchaseID : STRING - Purchase identifier

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_recordSupportPurchase";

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
    ["_itemClass", "", [""]],
    ["_purchaseID", "", [""]]
];

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

if (_itemClass isEqualTo "") exitWith {false};

if (_purchaseID isEqualTo "" || {count _purchaseID > 128}) exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {false};

if ((owner _unit) != _sender) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

if !(missionNamespace getVariable ["BLWK_supportDishFound", false]) exitWith {false};

// =============================================================
// RETRIEVE SERVER PRICE
// =============================================================

private _supports = missionNamespace getVariable ["BLWK_supports_array", []];

private _supportIndex = _supports findIf {
    (_x select 1) isEqualTo _itemClass
};

if (_supportIndex < 0) exitWith {
    [format ["Unknown support class: %1.", _itemClass], "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

private _price = (_supports select _supportIndex) select 0;

if !([_price, false] call ASX_fnc_isValidPointAmount) exitWith {false};

// =============================================================
// PREVENT DUPLICATE PURCHASE RECORDS
// =============================================================

private _processed = localNamespace getVariable "ASX_processedSupportPurchases";

private _transactionKey = format ["%1:%2", _uid, _purchaseID];

if (_transactionKey in _processed) exitWith {
    [format ["Duplicate support purchase ignored: %1.", _purchaseID], "DEBUG", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// RETRIEVE PLAYER ACCOUNT
// =============================================================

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
// BALANCE VALIDATION
// =============================================================

private _previousBalance = _account get "balance";

if (_previousBalance < _price) exitWith {

    _processed set [_transactionKey, "REJECTED"];

    [format ["ASX support expenditure not recorded for %1. Required: %2 | Balance: %3.", name _unit, _price, _previousBalance], "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// DEBIT ACCOUNT
// =============================================================

private _newBalance = _previousBalance - _price;

_account set ["balance", _newBalance];

_account set ["totalSpent", (_account get "totalSpent") + _price];

_processed set [_transactionKey, "RECORDED"];

[
    _uid,
    "SUPPORT_PURCHASE",
    _purchaseID,
    "COMMITTED",
    -_price,
    0,
    _itemClass
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SYNCHRONISE BALANCE
// =============================================================

private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

[_newBalance, _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];

// =============================================================
// LOG TRANSACTION
// =============================================================

[format ["Debited %1 points from %2. Reason: SUPPORT_PURCHASE (%3). Balance: %4 -> %5.", _price, name _unit, _itemClass, _previousBalance, _newBalance], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true