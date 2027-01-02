#include "..\..\..\Headers\Build Objects Properties Defines.hpp"

/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestBuildPurchase

Description:
    Validates and authorises payment for a personal
    construction purchase before object creation.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestBuildPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer || {!isRemoteExecuted}) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_itemClass", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]],
    ["_recoveryOnly", false, [true]]
];

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

if (_itemClass isEqualTo "") exitWith {false};

if !([_quote] call ASX_fnc_isValidPointAmount) exitWith {false};

if (_requestID isEqualTo "" || {count _requestID > 128}) exitWith {false};

_itemClass = toLowerANSI _itemClass;

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

// =============================================================
// RETRIEVE ACCOUNT AND TRANSACTION
// =============================================================

private _accounts = localNamespace getVariable "ASX_playerAccounts";

private _account = _accounts getOrDefault [_uid, createHashMap];

private _receipts = localNamespace getVariable "ASX_buildPurchaseReceipts";

private _transactionKey = format ["%1:%2", _uid, _requestID];

private _receipt = _receipts getOrDefault [_transactionKey, []];

// =============================================================
// RETURN RECEIPT
// =============================================================

private _fn_reply = {

    if (_uid in _accounts) then {

        private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

        [_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];
    };

    (_receipt select [0, 6]) remoteExecCall ["ASX_fnc_receiveBuildPurchase", _sender];
};

// =============================================================
// PREVENT DUPLICATE REQUESTS
// =============================================================

if !(_receipt isEqualTo []) exitWith {

    if !((_receipt select [0, 3]) isEqualTo [_itemClass, _quote, _requestID]) exitWith {false};

    if ((_receipt select 3) isEqualTo "APPROVED" && {
        (_receipt select 6) != _sender
    }) exitWith {false};

    call _fn_reply;

    true
};

// =============================================================
// VALIDATE PURCHASE
// =============================================================

private _success = false;

private _message = "";

private _price = -1;

call {

    if (_recoveryOnly) exitWith {
        _message = "Original construction purchase was not processed.";
    };

    if (!alive _unit) exitWith {
        _message = "You cannot purchase construction while dead.";
    };

    if !(_uid in _accounts) exitWith {
        _message = "Player economy account not found.";
    };

    private _properties = BLWK_buildableObjectsHash getOrDefault [_itemClass, []];

    if (_properties isEqualTo []) exitWith {
        _message = "Unknown construction item.";
    };

    if !(isClass (configFile >> "CfgVehicles" >> _itemClass)) exitWith {
        _message = "Invalid construction vehicle class.";
    };

    _price = _properties select PRICE;

    if !([_price] call ASX_fnc_isValidPointAmount) exitWith {
        _message = "Invalid construction price.";
    };

    if (_price isNotEqualTo _quote) exitWith {
        _message = "Construction price mismatch.";
    };

    // =========================================================
    // CHECK OUTSTANDING PURCHASES
    // =========================================================

    private _prefix = format ["%1:", _uid];

    private _pendingIndex = (keys _receipts) findIf {

        (_x find _prefix) isEqualTo 0 && {
            ((_receipts get _x) select 3) isEqualTo "APPROVED"
        }
    };

    if (_pendingIndex >= 0) exitWith {
        _message = "Previous construction purchase awaiting delivery.";
    };

    // =========================================================
    // AUTHORISE PAYMENT
    // =========================================================

    if (_price > 0) then {

        private _debitResult = [_account, _price] call ASX_fnc_debitAccount;

        if (_debitResult isEqualTo []) then {
            _message = "Insufficient points for this construction.";
        };
    };

    if (_message isNotEqualTo "") exitWith {};

    _success = true;

    _message = format [
        "Construction purchase approved for %1 points.",
        _price
    ];
};

// =============================================================
// STORE PURCHASE RECEIPT
// =============================================================

private _status = if (_success) then {"APPROVED"} else {"REJECTED"};

_receipt = [
    _itemClass,
    _quote,
    _requestID,
    _status,
    _message,
    "",
    _sender
];

_receipts set [_transactionKey, _receipt];

// =============================================================
// JOURNAL TRANSACTION
// =============================================================

[
    _uid,
    "BUILD_PURCHASE",
    _requestID,
    if (_success) then {"DEBITED"} else {"REJECTED"},
    if (_success) then {-_price} else {0},
    0,
    _itemClass
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SYNCHRONISE CLIENT
// =============================================================

call _fn_reply;

[
    format [
        "Construction purchase | Player: %1 | Class: %2 | Status: %3 | Price: %4.",
        name _unit,
        _itemClass,
        _status,
        _quote
    ],
    "INFO",
    "ECONOMY"
] call ASX_fnc_log;

_success