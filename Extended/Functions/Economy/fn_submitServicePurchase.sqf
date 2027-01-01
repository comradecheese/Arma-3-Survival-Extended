/* ----------------------------------------------------------------------------
Function: ASX_fnc_submitServicePurchase

Description:
    Submits a request to purchase a mission service.

Parameters:
    0: _service : STRING - HEAL or WEAPON_BOX

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_submitServicePurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface || {isNull player} || {!alive player}) exitWith {false};

if (isRemoteExecuted) exitWith {false};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {false};

params [
    ["_service", "", [""]]
];

if !(_service in ["HEAL", "WEAPON_BOX"]) exitWith {false};

// =============================================================
// CHECK PENDING PURCHASE
// =============================================================

private _pending = localNamespace getVariable ["ASX_pendingServicePurchase", []];

if !(_pending isEqualTo []) exitWith {

    _pending params ["_pendingService", "_pendingQuote", "_pendingID", "_pendingUnit"];

    [
        player,
        _pendingService,
        _pendingQuote,
        _pendingID,
        !(player isEqualTo _pendingUnit)
    ] remoteExecCall ["ASX_fnc_requestServicePurchase", 2];

    ["Previous service purchase awaiting confirmation. Retrying..."] call KISKA_fnc_notification;

    false
};

// =============================================================
// RETRIEVE SERVICE PRICE
// =============================================================

private _quote = switch (_service) do {

    case "HEAL": {
        missionNamespace getVariable ["BLWK_pointsForHeal", -1]
    };

    case "WEAPON_BOX": {
        getNumber (missionConfigFile >> "ASX_Settings" >> "weaponBoxSpinCost")
    };

    default {-1};
};

if (!finite _quote || {_quote < 0}) exitWith {false};

// =============================================================
// PREPARE TRANSACTION
// =============================================================

isNil {

    private _currentPoints = missionNamespace getVariable ["BLWK_playerKillPoints", 0];

    if (_currentPoints < _quote) exitWith {};

    if (_quote > 0 && {!([_quote] call BLWK_fnc_subtractPoints)}) exitWith {};

    private _sequence = (localNamespace getVariable ["ASX_servicePurchaseSequence", 0]) + 1;

    localNamespace setVariable ["ASX_servicePurchaseSequence", _sequence];

    private _requestID = format [
        "%1:%2:%3",
        clientOwner,
        floor (diag_tickTime * 1000),
        _sequence
    ];

    _pending = [_service, _quote, _requestID, player];

    localNamespace setVariable ["ASX_pendingServicePurchase", _pending];
};

if (_pending isEqualTo []) exitWith {
    ["You do not have enough points for this service."] call KISKA_fnc_errorNotification;

    false
};

// =============================================================
// SEND REQUEST
// =============================================================

_pending params ["_pendingService", "_pendingQuote", "_requestID", "_unit"];

[_unit, _pendingService, _pendingQuote, _requestID] remoteExecCall ["ASX_fnc_requestServicePurchase", 2];

// =============================================================
// RETRY UNCONFIRMED REQUEST
// =============================================================

[_pending] spawn {

    params ["_request"];

    _request params ["_service", "_quote", "_requestID", "_unit"];

    for "_attempt" from 1 to 4 do {

        sleep 2;

        if !((localNamespace getVariable ["ASX_pendingServicePurchase", []]) isEqualTo _request) exitWith {};

        if (!isNull player) then {

        [
            player,
            _service,
            _quote,
            _requestID,
            !(player isEqualTo _unit)
        ] remoteExecCall ["ASX_fnc_requestServicePurchase", 2];
};
    };

    if ((localNamespace getVariable ["ASX_pendingServicePurchase", []]) isEqualTo _request) then {
        ["Service purchase awaiting server confirmation."] call KISKA_fnc_notification;
    };
};

true