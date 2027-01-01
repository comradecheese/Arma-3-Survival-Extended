/* ----------------------------------------------------------------------------
Function: ASX_fnc_submitPoolAction

Description:
    Submits a community item pool transaction to the server.

Parameters:
    0: _action   : STRING - BUY or SELL
    1: _itemType : STRING - BUILD or SUPPORT
    2: _target   : STRING - Catalogue class or pool entry ID

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_submitPoolAction";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface || {isNull player}) exitWith {false};

if (isRemoteExecuted) exitWith {false};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {false};

params [
    ["_action", "", [""]],
    ["_itemType", "", [""]],
    ["_target", "", [""]]
];

_action = toUpper _action;
_itemType = toUpper _itemType;

if !(_action in ["BUY", "SELL", "WITHDRAW"]) exitWith {false};

if !(_itemType in ["BUILD", "SUPPORT"]) exitWith {false};

// =============================================================
// CHECK PENDING DELIVERY
// =============================================================

private _deliveryState = localNamespace getVariable ["ASX_pendingPoolDelivery", []];

if !(_deliveryState isEqualTo []) exitWith {

    if ((_deliveryState select 2) isEqualTo "FINALIZING") then {

        [
            player,
            _deliveryState select 0,
            _deliveryState select 1,
            _deliveryState select 3,
            _deliveryState select 4
        ] remoteExecCall ["ASX_fnc_completePoolWithdrawal", 2];
    };

    ["Previous pool delivery awaiting completion."] call KISKA_fnc_notification;

    false
};

// =============================================================
// CHECK PENDING TRANSACTION
// =============================================================

private _pending = localNamespace getVariable ["ASX_pendingPoolAction", []];

if !(_pending isEqualTo []) exitWith {

    ([player] + _pending) remoteExecCall ["ASX_fnc_requestPoolAction", 2];

    ["Previous pool transaction awaiting confirmation. Retrying..."] call KISKA_fnc_notification;

    false
};

// =============================================================
// RETRIEVE EXPECTED PRICE
// =============================================================

private _quote = -1;

switch (_action) do {

    case "BUY": {

        private _entry = [_itemType, _target] call ASX_fnc_getPoolCatalogueEntry;

        if !(_entry isEqualTo []) then {
            _quote = _entry select 2;
        };
    };

    case "SELL";
    case "WITHDRAW": {

        private _snapshot = missionNamespace getVariable ["ASX_poolSnapshot", []];

        private _index = _snapshot findIf {
            (_x select 0) isEqualTo _target && {(_x select 1) isEqualTo _itemType}
        };

        if (_index >= 0) then {
            _quote = (_snapshot select _index) select 4;
        };
    };
};

if (!finite _quote || {_quote < 0}) exitWith {
    ["Invalid community pool item."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// PREPARE TRANSACTION
// =============================================================

isNil {

    private _currentPoints = missionNamespace getVariable ["BLWK_playerKillPoints", 0];

    if (_action isEqualTo "BUY" && {_currentPoints < _quote}) exitWith {};

    if (_action isEqualTo "BUY" && {_quote > 0} && {!([_quote] call BLWK_fnc_subtractPoints)}) exitWith {};

    private _sequence = (localNamespace getVariable ["ASX_poolActionSequence", 0]) + 1;

    localNamespace setVariable ["ASX_poolActionSequence", _sequence];

    private _requestID = format [
        "%1:%2:%3",
        clientOwner,
        floor (diag_tickTime * 1000),
        _sequence
    ];

    _pending = [
        _action,
        _itemType,
        _target,
        _quote,
        _requestID
    ];

    localNamespace setVariable ["ASX_pendingPoolAction", _pending];

    localNamespace setVariable ["ASX_lastPoolAction", _pending];
};

if (_pending isEqualTo []) exitWith {
    ["Insufficient personal points."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// SEND REQUEST
// =============================================================

([player] + _pending) remoteExecCall ["ASX_fnc_requestPoolAction", 2];

// =============================================================
// RETRY UNCONFIRMED REQUESTS
// =============================================================

[_pending] spawn {
    params ["_request"];

    for "_attempt" from 1 to 4 do {

        sleep 2;

        if !((localNamespace getVariable ["ASX_pendingPoolAction", []]) isEqualTo _request) exitWith {};

        ([player] + _request) remoteExecCall ["ASX_fnc_requestPoolAction", 2];
    };

    sleep 2;

    if ((localNamespace getVariable ["ASX_pendingPoolAction", []]) isEqualTo _request) then {

        ["Community pool transaction awaiting confirmation.", "WARN", "ECONOMY"] call ASX_fnc_log;

        ["Community pool transaction awaiting confirmation. Retry the transaction."] call KISKA_fnc_notification;
    };
};

true