/* ----------------------------------------------------------------------------
Function: ASX_fnc_completeBuildPurchase

Description:
    Finalises an approved construction purchase and
    registers its delivered object, or refunds a
    reported failed creation.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_completeBuildPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer || {!isRemoteExecuted}) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

if !(_this isEqualType []) exitWith {false};

if (count _this != 6) exitWith {false};

if !((_this select 4) isEqualType true) exitWith {false};

if !((_this select 5) isEqualType objNull) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_itemClass", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]],
    ["_delivered", false, [true]],
    ["_object", objNull, [objNull]]
];

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

if (_requestID isEqualTo "" || {count _requestID > 128}) exitWith {false};

_itemClass = toLowerANSI _itemClass;

// =============================================================
// RETRIEVE APPROVED TRANSACTION
// =============================================================

private _receipts = localNamespace getVariable "ASX_buildPurchaseReceipts";

private _transactionKey = format ["%1:%2", _uid, _requestID];

private _receipt = _receipts getOrDefault [_transactionKey, []];

if (_receipt isEqualTo []) exitWith {false};

if !((_receipt select [0, 3]) isEqualTo [_itemClass, _quote, _requestID]) exitWith {false};

private _status = _receipt select 3;

private _accounts = localNamespace getVariable "ASX_playerAccounts";

if !(_uid in _accounts) exitWith {false};

private _account = _accounts get _uid;

// =============================================================
// REPLY FUNCTION
// =============================================================

private _fn_reply = {

    private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

    [_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];

    (_receipt select [0, 6]) remoteExecCall ["ASX_fnc_receiveBuildPurchase", _sender];
};

// =============================================================
// HANDLE REPEATED COMPLETION REQUESTS
// =============================================================

if (_status in ["DELIVERED", "REFUNDED"]) exitWith {

    call _fn_reply;

    _status isEqualTo "DELIVERED"
};

if (_status isNotEqualTo "APPROVED") exitWith {false};

if ((_receipt select 6) != _sender) exitWith {false};

// =============================================================
// VALIDATE DELIVERY
// =============================================================

if (!_delivered && {!isNull _object}) exitWith {false};

private _registeredObjects = localNamespace getVariable ["ASX_transferableBuildObjects", []];

private _objectID = "";

if (_delivered && {isNull _object}) exitWith {false};

if (_delivered && {(owner _object) != _sender}) exitWith {false};

if (_delivered && {(toLowerANSI (typeOf _object)) != _itemClass}) exitWith {false};

if (_delivered && {_object in _registeredObjects}) exitWith {false};

if (_delivered && {_object getVariable ["ASX_buildPurchaseProcessed", false]}) exitWith {false};

if (_delivered) then {
    _objectID = netId _object;
};

if (_delivered && {_objectID in ["", "0:0"]}) exitWith {false};

// =============================================================
// COMPLETE TRANSACTION
// =============================================================

private _message = "";

private _personalDelta = 0;

if (_delivered) then {

    // Register the paid construction object
    _object setVariable ["ASX_buildPurchaseProcessed", true];

    _object setVariable [
        "ASX_buildPurchaseDebited",
        _quote > 0
    ];

    _registeredObjects pushBackUnique _object;

    localNamespace setVariable [
        "ASX_transferableBuildObjects",
        _registeredObjects
    ];

    _status = "DELIVERED";

    _message = "Construction purchase completed.";

} else {

    // Refund a reported failed creation
    private _previousSpent = _account get "totalSpent";

    private _previousBalance = _account get "balance";

    private _newBalance = _previousBalance + _quote;

    if (_previousSpent >= _quote && {finite _newBalance}) then {

        _account set ["balance", _newBalance];

        _account set ["totalSpent", _previousSpent - _quote];

        _status = "REFUNDED";

        _personalDelta = _quote;

        _message = "Construction creation failed. Payment refunded.";

    } else {

        ["Construction refund could not be reconciled.", "ERROR", "ECONOMY"] call ASX_fnc_log;
    };
};

if (_status isEqualTo "APPROVED") exitWith {false};

// =============================================================
// UPDATE RECEIPT
// =============================================================

_receipt set [3, _status];

_receipt set [4, _message];

_receipt set [5, _objectID];

_receipts set [_transactionKey, _receipt];

// =============================================================
// JOURNAL COMPLETION
// =============================================================

[
    _uid,
    "BUILD_PURCHASE",
    _requestID,
    _status,
    _personalDelta,
    0,
    _itemClass
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SYNCHRONISE CLIENT
// =============================================================

call _fn_reply;

[
    format [
        "Construction purchase completed | Player: %1 | Class: %2 | Status: %3 | Request: %4.",
        name _unit,
        _itemClass,
        _status,
        _requestID
    ],
    "INFO",
    "ECONOMY"
] call ASX_fnc_log;

_status isEqualTo "DELIVERED"