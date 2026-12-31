/* ----------------------------------------------------------------------------
Function: ASX_fnc_isValidPointAmount

Description:
    Validates a numerical economy point amount.

Parameters:
    0: _amount    : NUMBER - Amount to validate
    1: _allowZero : BOOL - Whether zero is permitted
    2: _wholeOnly : BOOL - Whether fractional amounts are prohibited

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_isValidPointAmount";

// =============================================================
// PARAMETER VALIDATION
// =============================================================

if (isNil "_this") exitWith {false};

if !(_this isEqualType []) exitWith {false};

params [
    ["_amount", -1],
    ["_allowZero", true],
    ["_wholeOnly", false]
];

if !(_amount isEqualType 0) exitWith {false};

if !(_allowZero isEqualType true) exitWith {false};

if !(_wholeOnly isEqualType true) exitWith {false};

// =============================================================
// AMOUNT VALIDATION
// =============================================================

if (!finite _amount) exitWith {false};

if (_amount < 0) exitWith {false};

if (!_allowZero && {_amount isEqualTo 0}) exitWith {false};

if (_wholeOnly && {_amount != floor _amount}) exitWith {false};

true