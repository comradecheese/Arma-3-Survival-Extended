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

if (isRemoteExecuted) exitWith {false};

if (localNamespace getVariable ["ASX_clientInitialized", false]) exitWith {true};

["Initialising extended client systems...", "INFO", "INIT"] call ASX_fnc_log;

// =============================================================
// INITIALISE SYSTEMS
// =============================================================

// Future client-side systems will be initialised here.

// =============================================================
// ITEM RECLAIMER ACTION SYNCHRONISATION
// =============================================================

[] spawn {
    while {hasInterface} do {

        if (!isNull player) then {

            private _reclaimers = player nearObjects [
                "Land_GarbageContainer_open_F",
                30
            ];

            {
                if !(_x getVariable ["ASX_reclaimerActionsAdded", false]) then {

                    private _storageBox = _x getVariable ["BLWK_reclaimBox", objNull];

                    if (!isNull _storageBox) then {
                        [_x] call BLWK_fnc_itemReclaimer_addActions;
                    };
                };

            } forEach _reclaimers;
        };

        sleep 2;
    };
};

// =============================================================
// ECONOMY INITIALISATION
// =============================================================

localNamespace setVariable ["ASX_accountReady", false];

[] spawn {
    for "_attempt" from 1 to 10 do {
        if (localNamespace getVariable ["ASX_accountReady", false]) exitWith {};

        if (!isNull player) then {
            [player] remoteExecCall ["ASX_fnc_requestAccount", 2];
        };

        sleep 2;
    };

    if !(localNamespace getVariable ["ASX_accountReady", false]) then {
        ["Failed to synchronise player economy account.", "ERROR", "ECONOMY"] call ASX_fnc_log;
    };
};

// =============================================================
// INITIALISATION COMPLETE
// =============================================================

localNamespace setVariable ["ASX_clientInitialized", true];

["Extended client systems initialised successfully.", "INFO", "INIT"] call ASX_fnc_log;

true