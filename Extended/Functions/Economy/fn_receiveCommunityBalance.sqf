/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveCommunityBalance

Description:
    Synchronises the community points balance on a client.

Parameters:
    0: _balance : NUMBER - Community balance

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveCommunityBalance";

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_balance", -1, [123]]
];

if !([_balance] call ASX_fnc_isValidPointAmount) exitWith {false};

localNamespace setVariable ["ASX_clientCommunityPoints", _balance];

[format ["Community balance synchronised: %1 points.", _balance], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true