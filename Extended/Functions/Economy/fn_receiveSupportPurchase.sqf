/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveSupportPurchase

Description:
    Processes server-approved support purchases and
    transaction completion receipts.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveSupportPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface || {!isRemoteExecuted}) exitWith {false};

if (isRemoteExecutedJIP || {remoteExecutedOwner != 2}) exitWith {false};

params [
    ["_itemClass", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]],
    ["_status", "", [""]],
    ["_message", "", [""]]
];

private _pending = localNamespace getVariable ["ASX_pendingSupportPurchase", []];

if (count _pending != 6) exitWith {false};

if !((_pending select [0, 3]) isEqualTo [_itemClass, _quote, _requestID]) exitWith {false};

private _unit = _pending select 3;

private _phase = _pending select 4;

// =============================================================
// DELIVER APPROVED SUPPORT
// =============================================================

if (_status isEqualTo "APPROVED") exitWith {

    if (_phase isNotEqualTo "REQUESTING") exitWith {false};

    _pending set [4, "DELIVERING"];

    localNamespace setVariable ["ASX_pendingSupportPurchase", _pending];

    private _delivered = false;

    if (!isNull _unit && {_unit isEqualTo player} && {alive _unit} && {local _unit}) then {

        private _supports = missionNamespace getVariable ["BLWK_supports_array", []];

        private _index = _supports findIf {
            (_x select 1) isEqualTo _itemClass
        };

        if (_index >= 0) then {

            _delivered = [_index, true] call BLWK_fnc_purchaseSupport;
        };
    };

    if (isNil "_delivered") exitWith {

        ["Support delivery returned an unknown result.", "ERROR", "ECONOMY"] call ASX_fnc_log;

        false
    };

    if !(_delivered isEqualType true) exitWith {false};

    // Prevent a repeated approval from delivering another support
    _pending set [4, "FINALIZING"];

    _pending set [5, _delivered];

    localNamespace setVariable ["ASX_pendingSupportPurchase", _pending];

    [
        player,
        _itemClass,
        _quote,
        _requestID,
        _delivered
    ] remoteExecCall ["ASX_fnc_completeSupportPurchase", 2];

    true
};

// =============================================================
// HANDLE REJECTED PURCHASE
// =============================================================

if (_status isEqualTo "REJECTED") exitWith {

    if (_phase isNotEqualTo "REQUESTING") exitWith {false};

    localNamespace setVariable ["ASX_pendingSupportPurchase", []];

    [_message] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// HANDLE FINAL TRANSACTION RESULT
// =============================================================

if !(_status in ["DELIVERED", "REFUNDED"]) exitWith {false};

if (_phase isNotEqualTo "FINALIZING") exitWith {false};

localNamespace setVariable ["ASX_pendingSupportPurchase", []];

[_message] call KISKA_fnc_notification;

_status isEqualTo "DELIVERED"