/* ----------------------------------------------------------------------------
Function: ASX_fnc_getClientBalances

Description:
    Retrieves the locally cached server-approved economy balances
    and the currently available personal points.

Parameters:
    NONE

Returns:
    ARRAY
    0: Confirmed personal balance
    1: Confirmed community balance
    2: Available personal balance

    Returns [-1, -1, 0] if the account is not synchronised.
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_getClientBalances";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {[-1, -1, 0]};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {
    [-1, -1, 0]
};

// =============================================================
// RETRIEVE CONFIRMED BALANCES
// =============================================================

private _personalPoints = localNamespace getVariable ["ASX_clientPersonalPoints", -1];

private _communityPoints = localNamespace getVariable ["ASX_clientCommunityPoints", -1];

if !([_personalPoints] call ASX_fnc_isValidPointAmount) exitWith {[-1, -1, 0]};

if !([_communityPoints] call ASX_fnc_isValidPointAmount) exitWith {[-1, -1, 0]};

// =============================================================
// AVAILABLE PERSONAL BALANCE
// =============================================================

private _availablePoints = _personalPoints;

// =============================================================
// RETURN BALANCES
// =============================================================

[
    _personalPoints,
    _communityPoints,
    _availablePoints
]