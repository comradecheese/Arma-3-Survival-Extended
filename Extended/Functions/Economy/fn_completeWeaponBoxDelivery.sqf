/* ----------------------------------------------------------------------------
Function: ASX_completeWeaponBoxDelivery

Description:
    Finalises a random weapon box purchase and refunds
    confirmed delivery failures.

Parameters:
    0: _transactionKey : STRING
    1: _status         : STRING
    2: _message        : STRING

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_completeWeaponBoxDelivery";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params ["_transactionKey", "_status", "_message"];

if !(_status in ["DELIVERED", "REFUNDED", "UNCONFIRMED"]) exitWith {false};

private _completed = false;

// =============================================================
// FINALISE TRANSACTION
// =============================================================

isNil {

    private _pending = localNamespace getVariable "ASX_pendingWeaponBoxDeliveries";

    private _delivery = _pending getOrDefault [_transactionKey, []];

    if (_delivery isEqualTo []) exitWith {};

    _delivery params ["_uid", "_requestID", "_price", "_unit"];

    private _accounts = localNamespace getVariable "ASX_playerAccounts";

    if !(_uid in _accounts) exitWith {};

    private _account = _accounts get _uid;

    private _receipts = localNamespace getVariable "ASX_servicePurchaseReceipts";

    private _personalDelta = 0;

    private _success = true;

    // =============================================================
    // REFUND CONFIRMED FAILURE
    // =============================================================

    if (_status isEqualTo "REFUNDED") then {

        _account set ["balance", (_account get "balance") + _price];

        _account set ["totalSpent", (_account get "totalSpent") - _price];

        _personalDelta = _price;

        _success = false;
    };

    // =============================================================
    // STORE FINAL RECEIPT
    // =============================================================

    private _receipt = [
        "WEAPON_BOX",
        _price,
        _requestID,
        _success,
        _message
    ];

    _receipts set [_transactionKey, _receipt];

    _pending deleteAt _transactionKey;

    // =============================================================
    // RECORD TRANSACTION
    // =============================================================

    [
        _uid,
        "SERVICE_WEAPON_BOX",
        _requestID,
        _status,
        _personalDelta,
        0,
        _message
    ] call (localNamespace getVariable "ASX_appendTransaction");

    // =============================================================
    // SYNCHRONISE CLIENT
    // =============================================================

    if (!isNull _unit && {isPlayer _unit} && {getPlayerUID _unit isEqualTo _uid}) then {

        private _owner = owner _unit;

        private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

        [_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _owner];

        _receipt remoteExecCall ["ASX_fnc_receiveServicePurchase", _owner];
    };

    _completed = true;
};

_completed