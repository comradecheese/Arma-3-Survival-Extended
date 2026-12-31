/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveServicePurchase

Description:
    Processes a confirmed service purchase or refunds
    a rejected legacy payment.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveServicePurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_service", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]],
    ["_success", false, [true]],
    ["_message", "", [""]]
];

private _pending = localNamespace getVariable ["ASX_pendingServicePurchase", []];

if (count _pending != 4) exitWith {false};

if !((_pending select [0, 3]) isEqualTo [_service, _quote, _requestID]) exitWith {false};

private _unit = _pending select 3;

// =============================================================
// CLEAR PENDING TRANSACTION
// =============================================================

localNamespace setVariable ["ASX_pendingServicePurchase", []];

// =============================================================
// REFUND REJECTED PURCHASE
// =============================================================

if (!_success) exitWith {

    if (_quote > 0) then {
        [_quote] call BLWK_fnc_addPoints;
    };

    [_message] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// EXECUTE CONFIRMED SERVICE
// =============================================================

switch (_service) do {

    case "HEAL": {

        if (!isNull _unit && {_unit isEqualTo player} && {alive _unit} && {local _unit}) then {

            _unit setDamage 0;

            if (BLWK_dontUseRevive && {BLWK_ACELoaded}) then {
                [_unit] call ace_medical_treatment_fnc_fullHealLocal;
            };

            ["You have been healed."] call KISKA_fnc_notification;

        } else {

            ["Healing could not be delivered to the original player unit.", "WARN", "ECONOMY"] call ASX_fnc_log;
        };
    };

    case "WEAPON_BOX": {
        [_message] call KISKA_fnc_notification;
    };
};

true