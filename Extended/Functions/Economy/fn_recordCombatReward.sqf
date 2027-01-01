/* ----------------------------------------------------------------------------
Function: ASX_fnc_recordCombatReward

Description:
    Calculates a reward from a server-local combat event
    and credits the responsible player.

Parameters:
    0: _target     : OBJECT - Enemy unit or vehicle
    1: _instigator : OBJECT - Responsible player
    2: _eventType  : STRING - Combat event type
    3: _damage     : NUMBER - Damage reported by hit event

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_recordCombatReward";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (isRemoteExecuted) exitWith {false};

params [
    ["_target", objNull, [objNull]],
    ["_instigator", objNull, [objNull]],
    ["_eventType", "", [""]],
    ["_damage", 0, [123]]
];

if (isNull _target || {isNull _instigator}) exitWith {false};

if (isPlayer _target) exitWith {false};

if (!isPlayer _instigator) exitWith {false};

if !(_eventType in ["HIT", "INFANTRY_KILL", "VEHICLE_KILL", "DRONE_KILL"]) exitWith {false};

if (_eventType isEqualTo "HIT" && {!finite _damage || {_damage < 0}}) exitWith {false};

// =============================================================
// AIRCRAFT GUNNER STATUS
// =============================================================

private _isAircraftGunner = (vehicle _instigator) getVariable ["ASX_supportAircraft", false];

// =============================================================
// CALCULATE REWARD
// =============================================================

private _points = switch (_eventType) do {
    case "HIT": {
        if (_isAircraftGunner) then {
            1
        } else {
            private _damagePoints = (BLWK_pointsMultiForDamage * _damage) min BLWK_maxPointsForDamage;

            round (BLWK_pointsForHit + _damagePoints)
        }
    };

    case "INFANTRY_KILL": {
        private _killPoints = [_target] call BLWK_fnc_getPointsForKill;

        if (isNil "_killPoints") then {
            _killPoints = BLWK_pointsForKill;
        };

        if (_isAircraftGunner) then {
            _killPoints = round (_killPoints / 4);
        };

        _killPoints
    };

    case "VEHICLE_KILL";
    case "DRONE_KILL": {
        [_target] call BLWK_fnc_getPointsForKill
    };

    default {0};
};

if (isNil "_points") exitWith {false};

if !(_points isEqualType 0) exitWith {false};

if (!finite _points) exitWith {false};

_points = round _points;

if (_points <= 0) exitWith {false};

// =============================================================
// PREVENT DUPLICATE KILL REWARDS
// =============================================================

if (_eventType != "HIT") then {
    if (_target getVariable ["ASX_killRewardGranted", false]) then {
        _points = 0;
    };
};

if (_points <= 0) exitWith {false};

// =============================================================
// CREDIT REWARD
// =============================================================

private _success = [_instigator, _points, _eventType] call ASX_fnc_creditAccount;

if (!_success) exitWith {false};

private _isKill = _eventType != "HIT";

if (_isKill) then {

    _target setVariable ["ASX_killRewardGranted", true];
};

// =============================================================
// SYNCHRONISE LEGACY REWARD AND HIT MARKER
// =============================================================

private _uid = getPlayerUID _instigator;

private _owner = owner _instigator;

private _reward = [
    _uid,
    _target,
    _points,
    _isKill
];

if (isMultiplayer) then {

    if (_owner > 0) then {

        _reward remoteExecCall ["ASX_fnc_receiveCombatReward", _owner];
    };

} else {

    _reward call ASX_fnc_receiveCombatReward;
};

true