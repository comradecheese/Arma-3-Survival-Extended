/* ----------------------------------------------------------------------------
Function: ASX_fnc_completeSupportPurchase

Description:
    Finalises an approved support purchase or refunds
    a reported failed delivery.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_completeSupportPurchase";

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
    ["_delivered", false, [true]]
];

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

if (_requestID isEqualTo "" || {count _requestID > 128}) exitWith {false};

// =============================================================
// RETRIEVE APPROVED TRANSACTION
// =============================================================

private _receipts = localNamespace getVariable "ASX_supportPurchaseReceipts";

private _transactionKey = format ["%1:%2", _uid, _requestID];

private _receipt = _receipts getOrDefault [_transactionKey, []];

if (_receipt isEqualTo []) exitWith {false};

if !((_receipt select [0, 3]) isEqualTo [_itemClass, _quote, _requestID]) exitWith {false};

private _status = _receipt select 3;

if !(_status in ["APPROVED", "DELIVERED", "REFUNDED"]) exitWith {false};

private _accounts = localNamespace getVariable "ASX_playerAccounts";

if !(_uid in _accounts) exitWith {false};

private _account = _accounts get _uid;

// =============================================================
// FINALISE TRANSACTION
// =============================================================

if (_status isEqualTo "APPROVED") then {

    private _message = "";

    private _personalDelta = 0;

    if (_delivered) then {

        _status = "DELIVERED";

        _message = "Support purchase completed.";

    } else {

        private _previousSpent = _account get "totalSpent";

        if (_previousSpent >= _quote) then {

            private _previousBalance = _account get "balance";

            _account set ["balance", _previousBalance + _quote];

            _account set ["totalSpent", _previousSpent - _quote];

            _status = "REFUNDED";

            _personalDelta = _quote;

            _message = "Support delivery failed. Payment refunded.";

        } else {

            ["Support refund could not be reconciled.", "ERROR", "ECONOMY"] call ASX_fnc_log;
        };
    };

    if (_status isNotEqualTo "APPROVED") then {

        _receipt set [3, _status];

        _receipt set [4, _message];

        _receipts set [_transactionKey, _receipt];

        [
            _uid,
            "SUPPORT_PURCHASE",
            _requestID,
            _status,
            _personalDelta,
            0,
            _itemClass
        ] call (localNamespace getVariable "ASX_appendTransaction");

        [format ["Support purchase completed | Player: %1 | Status: %2 | Request: %3.", name _unit, _status, _requestID], "INFO", "ECONOMY"] call ASX_fnc_log;
    };
};

// =============================================================
// SYNCHRONISE BALANCE AND RETURN FINAL RECEIPT
// =============================================================

private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

[_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];

_receipt remoteExecCall ["ASX_fnc_receiveSupportPurchase", _sender];

_status isEqualTo "DELIVERED"