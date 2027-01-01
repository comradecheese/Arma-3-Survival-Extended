/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestAccount

Description:
    Creates or retrieves the requesting player's economy account
    and synchronises their balances.

Parameters:
    0: _unit : OBJECT - Requesting player

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestAccount";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]]
];

if (isNull _unit) exitWith {false};

if (!isPlayer _unit) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {false};

if ((owner _unit) != _sender) exitWith {
    ["Account request rejected: player ownership mismatch.", "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

// =============================================================
// CHECK PENDING SERVICE DELIVERIES
// =============================================================

private _pendingDeliveries = localNamespace getVariable "ASX_pendingWeaponBoxDeliveries";

private _pendingKeys = keys _pendingDeliveries;

private _pendingIndex = _pendingKeys findIf {

    ((_pendingDeliveries get _x) select 0) isEqualTo _uid
};

if (_pendingIndex >= 0) exitWith {

    [format ["Account synchronisation delayed for %1: pending service delivery.", _uid], "DEBUG", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// RETRIEVE ACCOUNT MANAGER
// =============================================================

private _accounts = localNamespace getVariable "ASX_playerAccounts";

// =============================================================
// CREATE ACCOUNT IF REQUIRED
// =============================================================

if !(_uid in _accounts) then {
    private _startingPoints = missionNamespace getVariable ["BLWK_startingKillPoints", 0];

    private _account = createHashMapFromArray [
        ["balance", _startingPoints],
        ["totalEarned", 0],
        ["totalSpent", 0]
    ];

    _accounts set [_uid, _account];

    [format ["Created account for %1 with %2 starting points.", name _unit, _startingPoints], "INFO", "ECONOMY"] call ASX_fnc_log;
} else {
    [format ["Retrieved existing account for %1.", name _unit], "DEBUG", "ECONOMY"] call ASX_fnc_log;
};

// =============================================================
// SYNCHRONISE BALANCES
// =============================================================

private _account = _accounts get _uid;

private _personalPoints = _account get "balance";
private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

[_personalPoints, _communityPoints, true] remoteExecCall ["ASX_fnc_receiveBalances", _sender];

true