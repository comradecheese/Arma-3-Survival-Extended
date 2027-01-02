/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveBuildPurchase

Description:
    Processes a server-authorised construction purchase receipt.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveBuildPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_className", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]],
    ["_status", "", [""]],
    ["_message", "", [""]],
    ["_objectNetID", "", [""]]
];

private _pending = localNamespace getVariable ["ASX_pendingBuildPurchase", []];

if (_pending isEqualTo []) exitWith {false};

if !((_pending select [0, 3]) isEqualTo [_className, _quote, _requestID]) exitWith {false};

private _phase = _pending select 4;

// =============================================================
// PROCESS PURCHASE RECEIPT
// =============================================================

switch (_status) do {

    case "APPROVED": {

        if (_phase isEqualTo "REQUESTING") then {

            _pending set [4, "DELIVERING"];

            localNamespace setVariable ["ASX_pendingBuildPurchase", _pending];

            [_className, true, [], _requestID] spawn BLWK_fnc_purchaseObject;
        };
    };

    case "REJECTED": {

        if (_phase isEqualTo "REQUESTING") then {

            localNamespace setVariable ["ASX_pendingBuildPurchase", []];

            [_message] call KISKA_fnc_errorNotification;
        };
    };

    case "DELIVERED": {

        if (_phase isEqualTo "FINALIZING" && {_pending select 5}) then {

            _pending set [4, "REGISTERED"];

            localNamespace setVariable ["ASX_pendingBuildPurchase", _pending];
        };
    };

    case "REFUNDED": {

        if (_phase isEqualTo "FINALIZING" && {!(_pending select 5)}) then {

            localNamespace setVariable ["ASX_pendingBuildPurchase", []];

            [_message] call KISKA_fnc_errorNotification;
        };
    };

    case "UNCONFIRMED": {

        _pending set [4, "UNCONFIRMED"];

        localNamespace setVariable ["ASX_pendingBuildPurchase", _pending];

        [_message] call KISKA_fnc_errorNotification;
    };
};

true