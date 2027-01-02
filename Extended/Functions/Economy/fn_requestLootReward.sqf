/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestLootReward

Description:
    Validates a loot reward claim and credits the
    responsible player's economy account.

Parameters:
    0: _unit       : OBJECT - Collecting player
    1: _object     : OBJECT - Reward object
    2: _rewardType : STRING - Reward category

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestLootReward";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_object", objNull, [objNull]],
    ["_rewardType", "", [""]]
];

if (isNull _unit || {isNull _object}) exitWith {false};

if (!isPlayer _unit || {!alive _unit}) exitWith {false};

if !(_rewardType in ["MONEY_PILE", "SUPPORT_DISH"]) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

if ((_unit distance _object) > 3) exitWith {false};

// =============================================================
// VALIDATE REGISTERED LOOT OBJECT
// =============================================================

private _rewardObjects = localNamespace getVariable "ASX_lootRewardObjects";

private _registeredObject = _rewardObjects getOrDefault [_rewardType, objNull];

if (isNull _registeredObject || {_registeredObject != _object}) exitWith {
    ["Loot reward rejected: unregistered or previously claimed object.", "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

if (_rewardType isEqualTo "SUPPORT_DISH" && {missionNamespace getVariable ["BLWK_supportDishFound", false]}) exitWith {false};

// =============================================================
// CALCULATE REWARD
// =============================================================

private _baseReward = missionNamespace getVariable ["BLWK_pointsForKill", -1];

if !(_baseReward isEqualType 0) exitWith {false};

if (!finite _baseReward || {_baseReward < 0}) exitWith {false};

private _multiplier = switch (_rewardType) do {

    case "MONEY_PILE": {30};

    case "SUPPORT_DISH": {20};

    default {0};
};

private _amount = round (_baseReward * _multiplier);

if (!finite _amount || {_amount < 0}) exitWith {false};

// =============================================================
// RETRIEVE PLAYER ACCOUNT
// =============================================================

private _accounts = localNamespace getVariable "ASX_playerAccounts";

if !(_uid in _accounts) exitWith {false};

private _account = _accounts get _uid;

// =============================================================
// CONSUME REWARD
// =============================================================

_rewardObjects deleteAt _rewardType;

private _rewardID = (localNamespace getVariable ["ASX_nextLootRewardID", 0]) + 1;

localNamespace setVariable ["ASX_nextLootRewardID", _rewardID];

// =============================================================
// CREDIT ASX ACCOUNT
// =============================================================

private _previousBalance = _account get "balance";

private _newBalance = _previousBalance + _amount;

_account set ["balance", _newBalance];

_account set ["totalEarned", (_account get "totalEarned") + _amount];

[
    _uid,
    _rewardType,
    str _rewardID,
    "COMMITTED",
    _amount,
    0,
    typeOf _object
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// PROCESS LOOT-SPECIFIC EVENTS
// =============================================================

private _onlyPlayers = call CBAP_fnc_players;

switch (_rewardType) do {

    case "MONEY_PILE": {

        missionNamespace setVariable ["BLWK_moneyPile", nil, true];

        ["pointsLootSound"] remoteExecCall ["playSound", _sender];
    };

    case "SUPPORT_DISH": {

        missionNamespace setVariable ["BLWK_supportDish", nil, true];

        missionNamespace setVariable ["BLWK_supportDishFound", true, true];

        ["TaskAssigned", ["Support", "Support Menu Unlocked at The Cuck Command Post"]] remoteExec ["BIS_fnc_showNotification", _onlyPlayers];

        ["comNoise"] remoteExec ["playSound", _onlyPlayers];
    };
};

// =============================================================
// REMOVE COLLECTED OBJECT
// =============================================================

deleteVehicle _object;

// =============================================================
// SYNCHRONISE PLAYER BALANCE
// =============================================================

private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

[_newBalance, _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];

// =============================================================
// SEND REWARD CONFIRMATION
// =============================================================

[_rewardID, _uid, _rewardType, _amount] remoteExecCall ["ASX_fnc_receiveLootReward", _sender];

// =============================================================
// LOG TRANSACTION
// =============================================================

[format ["Loot reward | ID: %1 | Player: %2 | Type: %3 | Amount: %4 | Balance: %5 -> %6.", _rewardID, name _unit, _rewardType, _amount, _previousBalance, _newBalance], "INFO", "ECONOMY"] call ASX_fnc_log;

true