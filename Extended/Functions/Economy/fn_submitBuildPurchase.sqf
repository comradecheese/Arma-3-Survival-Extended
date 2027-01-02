/* ----------------------------------------------------------------------------
Function: ASX_fnc_submitBuildPurchase

Description:
    Submits a personal construction purchase request
    to the authoritative server economy.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_submitBuildPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (isNull player) exitWith {false};

params [
    ["_className", "", [""]],
    ["_quote", -1, [123]]
];

private _pending = localNamespace getVariable ["ASX_pendingBuildPurchase", []];

// =============================================================
// RETRY EXISTING TRANSACTION
// =============================================================

if !(_pending isEqualTo []) exitWith {

    _pending params [
        "_pendingClass",
        "_pendingQuote",
        "_requestID",
        "_originalUnit",
        "_phase",
        "_delivered",
        "_object"
    ];

    switch (_phase) do {

        case "REQUESTING": {

            [
                player,
                _pendingClass,
                _pendingQuote,
                _requestID,
                player != _originalUnit
            ] remoteExecCall ["ASX_fnc_requestBuildPurchase", 2];
        };

        case "FINALIZING": {

            [
                player,
                _pendingClass,
                _pendingQuote,
                _requestID,
                _delivered,
                _object
            ] remoteExecCall ["ASX_fnc_completeBuildPurchase", 2];
        };

        default {

            ["A construction purchase is already pending."] call KISKA_fnc_errorNotification;
        };
    };

    true
};

if (!alive player) exitWith {false};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {false};

if (_className isEqualTo "") exitWith {false};

if !([_quote, true, true] call ASX_fnc_isValidPointAmount) exitWith {false};

if !(isNil "BLWK_heldObject") exitWith {false};

if !((localNamespace getVariable ["ASX_pendingPoolAction", []]) isEqualTo []) exitWith {false};

if !((localNamespace getVariable ["ASX_pendingPoolDelivery", []]) isEqualTo []) exitWith {false};

// =============================================================
// CHECK AVAILABLE BALANCE
// =============================================================

private _available = (call ASX_fnc_getClientBalances) select 2;

if (_quote > _available) exitWith {

    ["You do not have enough points for this item."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// CREATE TRANSACTION
// =============================================================

_className = toLowerANSI _className;

private _sequence = (localNamespace getVariable ["ASX_buildPurchaseSequence", 0]) + 1;

localNamespace setVariable ["ASX_buildPurchaseSequence", _sequence];

private _requestID = format [
    "BUILD_%1_%2_%3",
    clientOwner,
    diag_tickTime,
    _sequence
];

localNamespace setVariable [
    "ASX_pendingBuildPurchase",
    [
        _className,
        _quote,
        _requestID,
        player,
        "REQUESTING",
        false,
        objNull
    ]
];

// =============================================================
// SUBMIT REQUEST
// =============================================================

[
    player,
    _className,
    _quote,
    _requestID,
    false
] remoteExecCall ["ASX_fnc_requestBuildPurchase", 2];

true