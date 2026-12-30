/* ----------------------------------------------------------------------------
Function: ASX_fnc_netPong

Description:
    Receives a network test response from the server.

Parameters:
    NONE

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_netPong";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

// =============================================================
// PROCESS RESPONSE
// =============================================================

["Pong received from server.", "DEBUG", "NETWORK"] call ASX_fnc_log;

hint "ASX network test successful.";

true