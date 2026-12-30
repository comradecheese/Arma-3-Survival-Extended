/* ----------------------------------------------------------------------------
Function: ASX_fnc_receivePoolAction

Description:
    Processes a confirmed community item pool transaction.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receivePoolAction";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_action", "", [""]],
    ["_itemType", "", [""]],
    ["_target", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]],
    ["_success", false, [true]],
    ["_message", "", [""]],
    ["_deliveryClass", "", [""]]
];

private _pending = localNamespace getVariable ["ASX_pendingPoolAction", []];

if !(_pending isEqualTo [_action, _itemType, _target, _quote, _requestID]) exitWith {false};

// =============================================================
// CLEAR PENDING TRANSACTION
// =============================================================

localNamespace setVariable ["ASX_pendingPoolAction", []];

// =============================================================
// PROCESS APPROVED WITHDRAWAL
// =============================================================

if (_action isEqualTo "WITHDRAW" && {_success}) exitWith {

    localNamespace setVariable [
        "ASX_pendingPoolDelivery",
        [_target, _requestID, "DELIVERING"]
    ];

    if (isNull player || {!alive player} || {_deliveryClass isEqualTo ""}) exitWith {

        [_target, _requestID, false] call ASX_fnc_finishPoolWithdrawal;

        false
    };

    switch (_itemType) do {

        // =============================================================
        // DELIVER CONSTRUCTION OBJECT
        // =============================================================

        case "BUILD": {

            if !(isNil "BLWK_heldObject") exitWith {

                ["You cannot carry two objects at once."] call KISKA_fnc_errorNotification;

                [_target, _requestID, false] call ASX_fnc_finishPoolWithdrawal;
            };

            [
                _deliveryClass,
                true,
                [_target, _requestID]
            ] spawn BLWK_fnc_purchaseObject;
        };

        // =============================================================
        // DELIVER SUPPORT
        // =============================================================

        case "SUPPORT": {

            private _supports = missionNamespace getVariable ["BLWK_supports_array", []];

            private _index = _supports findIf {
                (_x select 1) isEqualTo _deliveryClass
            };

            if (_index < 0) exitWith {

                [_target, _requestID, false] call ASX_fnc_finishPoolWithdrawal;
            };

            private _delivered = [_index, true] call BLWK_fnc_purchaseSupport;

            if (isNil "_delivered") exitWith {

                ["Support delivery returned an unknown result.", "ERROR", "ECONOMY"] call ASX_fnc_log;
            };

            [_target, _requestID, _delivered] call ASX_fnc_finishPoolWithdrawal;
        };
    };

    true
};

// =============================================================
// PROCESS RESULT
// =============================================================

if (_success) then {

    // Successful sale of a pooled item
    if (_action isEqualTo "SELL" && {_quote > 0}) then {
        [_quote] call BLWK_fnc_addPoints;
    };

    [_message] call KISKA_fnc_notification;

} else {

    // Refund reserved points following a rejected purchase
    if (_action isEqualTo "BUY" && {_quote > 0}) then {
        [_quote] call BLWK_fnc_addPoints;
    };

    [_message] call KISKA_fnc_errorNotification;
};

// =============================================================
// LOG RESULT
// =============================================================

[format ["Pool transaction %1 | Action: %2 | Success: %3.", _requestID, _action, _success], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true