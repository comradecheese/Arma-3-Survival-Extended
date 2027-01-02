/* ----------------------------------------------------------------------------
Function: ASX_fnc_submitSupportPurchase

Description:
    Submits or retries a personal support purchase request.

Parameters:
    0: _itemClass : STRING
    1: _quote     : NUMBER

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_submitSupportPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface || {isNull player}) exitWith {false};

if (isRemoteExecuted) exitWith {false};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {false};

params [
    ["_itemClass", "", [""]],
    ["_quote", -1, [123]]
];

// =============================================================
// REQUEST TRANSMISSION
// =============================================================

private _fn_sendRequest = {

    params ["_class", "_price", "_id", "_unit", "_phase", "_delivered"];

    switch (_phase) do {

        case "REQUESTING": {

            [
                player,
                _class,
                _price,
                _id,
                !(player isEqualTo _unit)
            ] remoteExecCall ["ASX_fnc_requestSupportPurchase", 2];
        };

        case "FINALIZING": {

            [
                player,
                _class,
                _price,
                _id,
                _delivered
            ] remoteExecCall ["ASX_fnc_completeSupportPurchase", 2];
        };
    };
};

// =============================================================
// RETRY EXISTING TRANSACTION
// =============================================================

private _pending = localNamespace getVariable ["ASX_pendingSupportPurchase", []];

if !(_pending isEqualTo []) exitWith {

    _pending call _fn_sendRequest;

    true
};

// =============================================================
// VALIDATE NEW PURCHASE
// =============================================================

if (!alive player) exitWith {false};

if (_itemClass isEqualTo "") exitWith {false};

if !([_quote] call ASX_fnc_isValidPointAmount) exitWith {false};

if (count (player getVariable ["BIS_fnc_addCommMenuItem_menu", []]) >= 10) exitWith {

    ["You already have the maximum number of supports."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// PREPARE TRANSACTION
// =============================================================

isNil {

    private _availablePoints = (call ASX_fnc_getClientBalances) select 2;

    if (_availablePoints < _quote) exitWith {};

    private _sequence = (localNamespace getVariable ["ASX_supportPurchaseSequence", 0]) + 1;

    localNamespace setVariable ["ASX_supportPurchaseSequence", _sequence];

    private _requestID = format [
        "%1:%2:%3",
        clientOwner,
        floor (diag_tickTime * 1000),
        _sequence
    ];

    _pending = [
        _itemClass,
        _quote,
        _requestID,
        player,
        "REQUESTING",
        false
    ];

    localNamespace setVariable ["ASX_pendingSupportPurchase", _pending];
};

if (_pending isEqualTo []) exitWith {

    ["You do not have enough points for this support."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// SEND REQUEST
// =============================================================

_pending call _fn_sendRequest;

// =============================================================
// RETRY UNCONFIRMED TRANSACTIONS
// =============================================================

[_pending select 2] spawn {

    params ["_requestID"];

    for "_attempt" from 1 to 5 do {

        sleep 2;

        private _state = localNamespace getVariable ["ASX_pendingSupportPurchase", []];

        if (_state isEqualTo []) exitWith {};

        if ((_state select 2) isNotEqualTo _requestID) exitWith {};

        [] call ASX_fnc_submitSupportPurchase;
    };

    private _state = localNamespace getVariable ["ASX_pendingSupportPurchase", []];

    if (!(_state isEqualTo []) && {(_state select 2) isEqualTo _requestID}) then {

        ["Support purchase awaiting confirmation."] call KISKA_fnc_notification;

        [format ["Support purchase awaiting confirmation: %1.", _requestID], "WARN", "ECONOMY"] call ASX_fnc_log;
    };
};

true