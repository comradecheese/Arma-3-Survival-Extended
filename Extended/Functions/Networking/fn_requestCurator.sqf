/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestCurator

Description:
    Authorizes and processes Zeus assignment requests
    on the server.

Parameters:
    0: _unit     : OBJECT - Requesting player
    1: _isManual : BOOL   - Manual reassignment request

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestCurator";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer || {!canSuspend}) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_isManual", false, [true]]
];

if (isNull _unit || {!isPlayer _unit} || {!alive _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _remote = isRemoteExecuted;

private _sender = if (_remote) then {
    remoteExecutedOwner
} else {
    clientOwner
};

if (_remote && {(_sender <= 0) || {(owner _unit) != _sender}}) exitWith {false};

if (!_remote && {!hasInterface || {_unit != player}}) exitWith {false};

// =============================================================
// AUTHORIZE ADMINISTRATOR
// =============================================================

private _authorized = _sender isEqualTo 2 || {!isMultiplayer && {!_remote}};

if (!_authorized && {isDedicated}) then {

    _authorized = (admin _sender) > 0;
};

if (!_authorized) exitWith {

    [
        format [
            "Unauthorized curator request from owner %1.",
            _sender
        ],
        "WARN",
        "NETWORK"
    ] call ASX_fnc_log;

    false
};

// =============================================================
// RETRIEVE MISSION CURATOR
// =============================================================

private _curator = missionNamespace getVariable ["BLWK_zeus", objNull];

if (isNull _curator) exitWith {false};

private _assignedUnit = getAssignedCuratorUnit _curator;

if (_assignedUnit isEqualTo _unit) exitWith {true};

if (!isNull _assignedUnit && {alive _assignedUnit}) exitWith {false};

// =============================================================
// RELEASE PREVIOUS ASSIGNMENT
// =============================================================

if (!isNull _assignedUnit) then {

    unassignCurator _curator;
};

private _deadline = diag_tickTime + 5;

waitUntil {

    sleep 0.1;

    isNull (getAssignedCuratorUnit _curator) || {
        diag_tickTime >= _deadline
    }
};

if (!isNull (getAssignedCuratorUnit _curator)) exitWith {false};

if (isNull _unit || {!alive _unit} || {!isPlayer _unit}) exitWith {false};

if (_remote && {(owner _unit) != _sender}) exitWith {false};

if (_sender != 2 && {isDedicated} && {(admin _sender) <= 0}) exitWith {false};

// =============================================================
// ASSIGN CURATOR
// =============================================================

_unit assignCurator _curator;

[
    format [
        "Curator assignment requested for %1.",
        name _unit
    ],
    "INFO",
    "NETWORK"
] call ASX_fnc_log;

true