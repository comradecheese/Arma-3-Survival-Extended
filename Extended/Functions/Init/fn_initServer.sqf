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

if (isRemoteExecuted) exitWith {false};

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
// PLAYER DISCONNECTION CLEANUP
// =============================================================

if (isMultiplayer) then {

    addMissionEventHandler ["HandleDisconnect", {

        params ["_unit", "_id", "_uid", "_name"];

        if (isNull _unit || {_uid isEqualTo ""}) exitWith {false};
        if (_unit isKindOf "HeadlessClient_F") exitWith {false};

        [format ["Player disconnected: %1.", _name], "INFO", "PLAYER"] call ASX_fnc_log;

        [_unit, _name] spawn {

            params ["_unit", "_name"];

            private _timeout = diag_tickTime + 5;

            waitUntil {
                sleep 0.1;

                isNull _unit ||
                {local _unit && {!isPlayer _unit}} ||
                {diag_tickTime >= _timeout}
            };

            if (isNull _unit) exitWith {};

            if (!local _unit || {isPlayer _unit}) exitWith {
                [format ["Could not safely remove disconnected unit: %1.", _name], "WARN", "PLAYER"] call ASX_fnc_log;
            };

            // Remove the unit from its vehicle before deletion
            if (!isNull (objectParent _unit)) then {
                unassignVehicle _unit;
                moveOut _unit;
            };

            if (!isNull (objectParent _unit)) exitWith {
                [format ["Disconnected unit remains in vehicle: %1.", _name], "WARN", "PLAYER"] call ASX_fnc_log;
            };

            deleteVehicle _unit;

            [format ["Removed disconnected player unit: %1.", _name], "INFO", "PLAYER"] call ASX_fnc_log;
        };

        false
    }];
};

// =============================================================
// INITIALISATION COMPLETE
// =============================================================

localNamespace setVariable ["ASX_serverInitialized", true];

missionNamespace setVariable ["ASX_serverInitialized", true, true];

["Extended server systems initialised successfully.", "INFO", "INIT"] call ASX_fnc_log;

true