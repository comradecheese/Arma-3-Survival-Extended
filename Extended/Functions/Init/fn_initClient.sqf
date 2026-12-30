/* ----------------------------------------------------------------------------
Function: ASX_fnc_initClient

Description:
    Initialises client-side Arma 3 Survival Extended systems.

Parameters:
    NONE

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_initClient";

if (!hasInterface) exitWith {false};

if (localNamespace getVariable ["ASX_clientInitialized", false]) exitWith {true};

diag_log "[ASX][CLIENT] Initialising extended systems...";

// =============================================================
// INITIALISE SYSTEMS
// =============================================================

// Future client-side systems will be initialised here.

// =============================================================
// INITIALISATION COMPLETE
// =============================================================

localNamespace setVariable ["ASX_clientInitialized", true];

diag_log "[ASX][CLIENT] Extended systems initialised successfully.";

true