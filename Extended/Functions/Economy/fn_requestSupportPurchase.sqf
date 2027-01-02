/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestSupportPurchase

Description:
    Validates and approves a personal support purchase.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestSupportPurchase";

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

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

// =============================================================
// RETRIEVE TRANSACTION STATE
// =============================================================

private _receipts = localNamespace getVariable "ASX_supportPurchaseReceipts";

private _transactionKey = format ["%1:%2", _uid, _requestID];

private _receipt = _receipts getOrDefault [_transactionKey, []];

private _accounts = localNamespace getVariable "ASX_playerAccounts";

private _account = _accounts getOrDefault [_uid, createHashMap];

// =============================================================
// RETURN RECEIPT
// =============================================================

private _fn_reply = {

    if (_uid in _accounts) then {

        private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

        [_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];
    };

    _receipt remoteExecCall ["ASX_fnc_receiveSupportPurchase", _sender];
};

// =============================================================
// PREVENT DUPLICATE PURCHASES
// =============================================================

if !(_receipt isEqualTo []) exitWith {

    if !((_receipt select [0, 3]) isEqualTo [_itemClass, _quote, _requestID]) exitWith {false};

    call _fn_reply;

    true
};

// =============================================================
// SERVER PURCHASE VALIDATION
// =============================================================

private _success = false;

private _message = "";

private _price = -1;

call {

    if (_recoveryOnly) exitWith {
        _message = "Original support purchase was not processed.";
    };

    if (!alive _unit) exitWith {
        _message = "You cannot purchase support while dead.";
    };

    if !(missionNamespace getVariable ["BLWK_supportDishFound", false]) exitWith {
        _message = "Support purchases have not been unlocked.";
    };

    if !(_uid in _accounts) exitWith {
        _message = "Player economy account not found.";
    };

    private _supports = missionNamespace getVariable ["BLWK_supports_array", []];

    private _index = _supports findIf {
        (_x select 1) isEqualTo _itemClass
    };

    if (_index < 0) exitWith {
        _message = "Unknown support class.";
    };

    if !(isClass (missionConfigFile >> "CfgCommunicationMenu" >> _itemClass)) exitWith {
        _message = "Invalid communication menu support.";
    };

    _price = (_supports select _index) select 0;

    if !([_price] call ASX_fnc_isValidPointAmount) exitWith {
        _message = "Invalid support price.";
    };

    if (_price isNotEqualTo _quote) exitWith {
        _message = "Support price mismatch.";
    };

    // =========================================================
    // AUTHORISE PAYMENT
    // =========================================================

    if (_price > 0) then {

        private _result = [_account, _price] call ASX_fnc_debitAccount;

        if (_result isEqualTo []) then {
            _message = "Insufficient points for this support.";
        };
    };

    if (_message isNotEqualTo "") exitWith {};

    _success = true;

    _message = format ["Support purchase approved for %1 points.", _price];
};

// =============================================================
// STORE TRANSACTION RECEIPT
// =============================================================

private _status = if (_success) then {"APPROVED"} else {"REJECTED"};

_receipt = [
    _itemClass,
    _quote,
    _requestID,
    _status,
    _message
];

_receipts set [_transactionKey, _receipt];

[
    _uid,
    "SUPPORT_PURCHASE",
    _requestID,
    if (_success) then {"DEBITED"} else {"REJECTED"},
    if (_success) then {-_price} else {0},
    0,
    _itemClass
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// NOTIFY CLIENT
// =============================================================

call _fn_reply;

[format ["Support purchase | Player: %1 | Class: %2 | Status: %3 | Price: %4.", name _unit, _itemClass, _status, _quote], "INFO", "ECONOMY"] call ASX_fnc_log;

_success