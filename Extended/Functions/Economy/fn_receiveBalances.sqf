/* ----------------------------------------------------------------------------
Function: ASX_fnc_receiveBalances

Description:
    Receives updated economy balances from the server.

Parameters:
    0: _personalPoints  : NUMBER - Personal balance
    1: _communityPoints : NUMBER - Community balance

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_receiveBalances";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (remoteExecutedOwner != 2) exitWith {false};

params [
    ["_personalPoints", -1, [123]],
    ["_communityPoints", -1, [123]]
];

if !([_personalPoints] call ASX_fnc_isValidPointAmount) exitWith {false};

if !([_communityPoints] call ASX_fnc_isValidPointAmount) exitWith {false};

// =============================================================
// UPDATE LOCAL BALANCES
// =============================================================

localNamespace setVariable ["ASX_clientPersonalPoints", _personalPoints];
localNamespace setVariable ["ASX_clientCommunityPoints", _communityPoints];

// =============================================================
// ACCOUNT READY
// =============================================================

localNamespace setVariable ["ASX_accountReady", true];

[format ["Balances synchronised. Personal: %1 | Community: %2", _personalPoints, _communityPoints], "DEBUG", "ECONOMY"] call ASX_fnc_log;

true