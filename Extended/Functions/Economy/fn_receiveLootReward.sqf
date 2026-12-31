/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveLootReward

Description:
    Processes a confirmed loot reward and credits the
    player's legacy BLWK personal balance.

Parameters:
    0: _rewardID   : NUMBER - Server reward identifier
    1: _uid        : STRING - Receiving player's UID
    2: _rewardType : STRING - Reward category
    3: _amount     : NUMBER - Awarded points

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveLootReward";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_rewardID", -1, [123]],
    ["_uid", "", [""]],
    ["_rewardType", "", [""]],
    ["_amount", -1, [123]]
];

if (_rewardID <= 0) exitWith {false};

if (!finite _amount || {_amount < 0}) exitWith {false};

if (getPlayerUID player != _uid) exitWith {false};

if !(_rewardType in ["MONEY_PILE", "SUPPORT_DISH"]) exitWith {false};

// =============================================================
// PREVENT DUPLICATE REWARDS
// =============================================================

private _receipts = localNamespace getVariable ["ASX_receivedLootRewards", createHashMap];

if (_rewardID in _receipts) exitWith {false};

_receipts set [_rewardID, true];

localNamespace setVariable ["ASX_receivedLootRewards", _receipts];

// =============================================================
// CREDIT LEGACY ACCOUNT
// =============================================================

if (_amount > 0) then {
    [_amount] call BLWK_fnc_addPoints;
};

// =============================================================
// DISPLAY NOTIFICATION
// =============================================================

private _message = switch (_rewardType) do {

    case "MONEY_PILE": {
        format ["Collected %1 points.", _amount]
    };

    case "SUPPORT_DISH": {
        format ["Support menu unlocked. Awarded %1 points.", _amount]
    };

    default {""};
};

[_message] call KISKA_fnc_notification;

// =============================================================
// LOG REWARD
// =============================================================

[format ["Received loot reward %1 | Type: %2 | Amount: %3.", _rewardID, _rewardType, _amount], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true