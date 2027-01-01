#include "..\..\Headers\params menu common defines.hpp"
/* ----------------------------------------------------------------------------
Function: KISKA_fnc_paramsMenu_paramChangedRemote

Description:
    Acts as a go between for any admin that is setting parameters remotely on a server.

Instead of the admin sending the networked info, it first is sent to the server and then
     sent to all other machines.

Parameters:
	0: _paramSerial : <NUMBER> - The serialized param config
    1: _newValue : <NUMBER, STRING, or BOOL> - The updated value to set

Returns:
	NOTHING

Examples:
    (begin example)
        [_paramSerial,_newValue] remoteExecCall ["KISKA_fnc_paramsMenu_paramChangedRemote", 2];
    (end)

Author:
	Ansible2
    Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "KISKA_fnc_paramsMenu_paramChangedRemote";

// =============================================================
// VALIDATE EXECUTION CONTEXT
// =============================================================

if (!isServer) exitWith {};

if (!isRemoteExecuted) exitWith {};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {};

// =============================================================
// VALIDATE ADMINISTRATOR
// =============================================================

private _asxSender = remoteExecutedOwner;

if (_asxSender <= 0) exitWith {};

if (_asxSender != 2 && {
    !isDedicated || {(admin _asxSender) <= 0}
}) exitWith {

    [
        format ["Unauthorized mission parameter request from owner %1.", _asxSender],
        "WARN",
        "NETWORK"
    ] call ASX_fnc_log;
};

params [
    ["_paramSerial",-1,[123]],
    ["_newValue",-1,[123,"",true]]
];

// =============================================================
// VALIDATE PARAMETER INDEX
// =============================================================

if (!finite _paramSerial) exitWith {};

if (_paramSerial != floor _paramSerial) exitWith {};

if !(GET_ARE_PARAMS_CACHED) then {

    call KISKA_fnc_paramsMenu_cacheConfig;
};

private _paramConfigs = GET_PARAM_CONFIGS_FULL;

if (_paramSerial < 0 || {_paramSerial >= count _paramConfigs}) exitWith {};

[_paramSerial,_newValue] remoteExec ["KISKA_fnc_paramsMenu_paramChanged", 0, [_paramSerial] call KISKA_fnc_paramsMenu_getJIPQueueId];


nil
