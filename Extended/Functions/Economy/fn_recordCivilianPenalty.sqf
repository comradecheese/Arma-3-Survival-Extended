/* ----------------------------------------------------------------------------
Function: ASX_fnc_recordCivilianPenalty

Description:
    Processes a civilian casualty penalty from a
    server-local event.

Parameters:
    0: _civilian    : OBJECT - Civilian NPC
    1: _instigator  : OBJECT - Responsible player

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_recordCivilianPenalty";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (isRemoteExecuted || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_civilian", objNull, [objNull]],
    ["_instigator", objNull, [objNull]]
];

if (isNull _civilian || {isNull _instigator}) exitWith {false};

if (!local _civilian || {alive _civilian}) exitWith {false};

if (!isPlayer _instigator) exitWith {false};

if !(_civilian getVariable ["ASX_registeredCivilian", false]) exitWith {false};

// =============================================================
// PREVENT DUPLICATE PENALTIES
// =============================================================

if (_civilian getVariable ["ASX_civilianPenaltyApplied", false]) exitWith {false};

// =============================================================
// CALCULATE PENALTY
// =============================================================

private _baseReward = missionNamespace getVariable ["BLWK_pointsForKill", -1];

if !(_baseReward isEqualType 0) exitWith {false};

if (!finite _baseReward || {_baseReward < 0}) exitWith {false};

private _requestedPenalty = round (_baseReward * 10);

if (!finite _requestedPenalty) exitWith {false};

// =============================================================
// RETRIEVE PLAYER ACCOUNT
// =============================================================

private _uid = getPlayerUID _instigator;

if (_uid isEqualTo "") exitWith {false};

private _accounts = localNamespace getVariable "ASX_playerAccounts";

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
// CALCULATE APPLIED PENALTY
// =============================================================

private _previousBalance = _account get "balance";

if (_previousBalance < 0) exitWith {false};

private _appliedPenalty = _requestedPenalty min _previousBalance;

private _newBalance = _previousBalance - _appliedPenalty;

// =============================================================
// REGISTER PENALTY
// =============================================================

_civilian setVariable ["ASX_civilianPenaltyApplied", true];

private _penaltyID = (localNamespace getVariable ["ASX_nextCivilianPenaltyID", 0]) + 1;

localNamespace setVariable ["ASX_nextCivilianPenaltyID", _penaltyID];

// =============================================================
// DEBIT ACCOUNT
// =============================================================

_account set ["balance", _newBalance];

_account set ["totalSpent", (_account get "totalSpent") + _appliedPenalty];

private _totalPenalties = _account getOrDefault ["totalPenalties", 0];

_account set ["totalPenalties", _totalPenalties + _appliedPenalty];

[
    _uid,
    "CIVILIAN_PENALTY",
    str _penaltyID,
    "COMMITTED",
    -_appliedPenalty,
    0,
    format ["Requested penalty: %1", _requestedPenalty]
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SYNCHRONISE CLIENT
// =============================================================

private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

private _owner = owner _instigator;

if (_owner > 0) then {

    [_newBalance, _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _owner];

    [_civilian, _penaltyID, _uid, _appliedPenalty] remoteExecCall ["BLWK_fnc_handleCivilianKilledEventPlayer", _owner];
};

// =============================================================
// LOG TRANSACTION
// =============================================================

[format ["Civilian penalty | ID: %1 | Player: %2 | Requested: %3 | Applied: %4 | Balance: %5 -> %6.", _penaltyID, name _instigator, _requestedPenalty, _appliedPenalty, _previousBalance, _newBalance], "INFO", "ECONOMY"] call ASX_fnc_log;

true