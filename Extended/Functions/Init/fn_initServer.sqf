/* ----------------------------------------------------------------------------
Function: ASX_fnc_initServer

Description:
    Initialises server-side Arma 3 Survival Extended systems.

Parameters:
    NONE

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_initServer";

if (!isServer) exitWith {false};

if (localNamespace getVariable ["ASX_serverInitialized", false]) exitWith {true};

["Initialising extended server systems...", "INFO", "INIT"] call ASX_fnc_log;

// =============================================================
// INITIALISE SYSTEMS
// =============================================================

if !(call ASX_fnc_initEconomy) exitWith {
    ["Failed to initialise economy manager.", "ERROR", "INIT"] call ASX_fnc_log;

    false
};

// =============================================================
// INITIALISATION COMPLETE
// =============================================================

localNamespace setVariable ["ASX_serverInitialized", true];

missionNamespace setVariable ["ASX_serverInitialized", true, true];

["Extended server systems initialised successfully.", "INFO", "INIT"] call ASX_fnc_log;

true