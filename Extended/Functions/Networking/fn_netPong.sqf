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

diag_log "[ASX][NETWORK][CLIENT] Pong received from server.";

hint "ASX network test successful.";

true