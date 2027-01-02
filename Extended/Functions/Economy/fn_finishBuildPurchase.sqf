/* ----------------------------------------------------------------------------
Function: ASX_fnc_finishBuildPurchase

Description:
    Reports the outcome of an authorised construction delivery.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_finishBuildPurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

params [
    ["_requestID", "", [""]],
    ["_delivered", false, [true]],
    ["_object", objNull, [objNull]]
];

private _pending = localNamespace getVariable ["ASX_pendingBuildPurchase", []];

if (_pending isEqualTo []) exitWith {false};

if ((_pending select 2) != _requestID) exitWith {false};

if ((_pending select 4) != "DELIVERING") exitWith {false};

// =============================================================
// RECORD DELIVERY OUTCOME
// =============================================================

_pending set [4, "FINALIZING"];
_pending set [5, _delivered];
_pending set [6, _object];

localNamespace setVariable ["ASX_pendingBuildPurchase", _pending];

// =============================================================
// REPORT DELIVERY
// =============================================================

[] call ASX_fnc_submitBuildPurchase;

true