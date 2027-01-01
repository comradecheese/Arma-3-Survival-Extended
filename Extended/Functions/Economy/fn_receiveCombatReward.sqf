/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveCombatReward

Description:
    Applies a server-approved combat reward to the
    legacy player balance and displays its hit marker.

Parameters:
    0: _uid    : STRING
    1: _target : OBJECT
    2: _points : NUMBER
    3: _isKill : BOOL

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveCombatReward";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (isMultiplayer && {!isRemoteExecuted || {isRemoteExecutedJIP} || {remoteExecutedOwner != 2}}) exitWith {false};

if (!isMultiplayer && {!isServer || {isRemoteExecuted}}) exitWith {false};

params [
    ["_uid", "", [""]],
    ["_target", objNull, [objNull]],
    ["_points", -1, [123]],
    ["_isKill", false, [true]]
];

if (isNull player) exitWith {false};

if (getPlayerUID player != _uid) exitWith {false};

if !([_points, false, true] call ASX_fnc_isValidPointAmount) exitWith {false};

// =============================================================
// APPLY LEGACY REWARD
// =============================================================

if (!isMultiplayer || {localNamespace getVariable ["ASX_accountReady", false]}) then {

    [_points] call BLWK_fnc_addPoints;
};

// =============================================================
// DISPLAY HIT MARKER
// =============================================================

if (!isNull _target) then {

    [_target, _points, _isKill] call BLWK_fnc_createHitMarker;
};

true