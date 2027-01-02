/* ----------------------------------------------------------------------------
Function: ASX_fnc_debitAccount

Description:
    Debits a validated server-side economy account.

    The calling function is responsible for player authentication,
    transaction identification, journalling and synchronisation.

Parameters:
    0: _account : HASHMAP - Server-side economy account
    1: _amount  : NUMBER - Points to debit

Returns:
    ARRAY - Previous balance and new balance
    Empty array on failure.
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_debitAccount";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {[]};

if (canSuspend) exitWith {[]};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {[]};

params [
    ["_account", createHashMap],
    ["_amount", -1]
];

if !(_account isEqualType createHashMap) exitWith {[]};

if !([_amount, false] call ASX_fnc_isValidPointAmount) exitWith {[]};

// =============================================================
// RETRIEVE ACCOUNT VALUES
// =============================================================

private _previousBalance = _account getOrDefault ["balance", -1];

private _previousSpent = _account getOrDefault ["totalSpent", -1];

if !([_previousBalance] call ASX_fnc_isValidPointAmount) exitWith {[]};

if !([_previousSpent] call ASX_fnc_isValidPointAmount) exitWith {[]};

// =============================================================
// VALIDATE AVAILABLE BALANCE
// =============================================================

if (_previousBalance < _amount) exitWith {[]};

// =============================================================
// CALCULATE NEW VALUES
// =============================================================

private _newBalance = _previousBalance - _amount;

private _newSpent = _previousSpent + _amount;

if (!finite _newSpent) exitWith {[]};

// =============================================================
// DEBIT ACCOUNT
// =============================================================

_account set ["balance", _newBalance];

_account set ["totalSpent", _newSpent];

// =============================================================
// RETURN RESULT
// =============================================================

[
    _previousBalance,
    _newBalance
]