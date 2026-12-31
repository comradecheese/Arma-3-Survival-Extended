/* ----------------------------------------------------------------------------
Function: ASX_fnc_creditAccount

Description:
    Credits a player's server-side economy account and
    synchronises their updated balance.

Parameters:
    0: _unit   : OBJECT - Player receiving points
    1: _amount : NUMBER - Amount to credit
    2: _reason : STRING - Reason for credit

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_creditAccount";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (isRemoteExecuted) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_amount", 0, [123]],
    ["_reason", "UNKNOWN", [""]]
];

if (isNull _unit) exitWith {false};

if (!isPlayer _unit) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

if (!finite _amount) exitWith {false};

_amount = round _amount;

if (_amount <= 0) exitWith {false};

// =============================================================
// RETRIEVE ACCOUNT
// =============================================================

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

private _accounts = localNamespace getVariable "ASX_playerAccounts";

// Create account if a reward arrives before the client requests it
private _account = _accounts getOrDefault [
    _uid,
    createHashMapFromArray [
        ["balance", missionNamespace getVariable ["BLWK_startingKillPoints", 0]],
        ["totalEarned", 0],
        ["totalSpent", 0]
    ],
    true
];

// =============================================================
// CREDIT POINTS
// =============================================================

private _previousBalance = _account get "balance";
private _newBalance = _previousBalance + _amount;

_account set ["balance", _newBalance];

_account set ["totalEarned", (_account get "totalEarned") + _amount];

[
    _uid,
    "POINT_REWARD",
    "",
    "COMMITTED",
    _amount,
    0,
    _reason
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SYNCHRONISE BALANCE
// =============================================================

private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

private _owner = owner _unit;

if (_owner > 0) then {
    [_newBalance, _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _owner];
};

// =============================================================
// LOG TRANSACTION
// =============================================================

[format ["Credited %1 points to %2. Reason: %3. Balance: %4 -> %5.", _amount, name _unit, _reason, _previousBalance, _newBalance], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true