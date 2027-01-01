/* ----------------------------------------------------------------------------
Function: ASX_fnc_netPing

Description:
    Receives a network test request on the server and responds
    to the originating client.

Parameters:
    NONE

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_netPing";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {false};

// =============================================================
// PROCESS REQUEST
// =============================================================

[format ["Server received ping from owner %1.", _sender], "DEBUG", "NETWORK"] call ASX_fnc_log;

// =============================================================
// SEND RESPONSE
// =============================================================

[] remoteExecCall ["ASX_fnc_netPong", _sender];

true