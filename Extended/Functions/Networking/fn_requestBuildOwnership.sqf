/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestBuildOwnership

Description:
    Validates and processes a construction object ownership
    transfer request.

Parameters:
    0: _unit   : OBJECT - Requesting player
    1: _object : OBJECT - Construction object

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestBuildOwnership";

// =============================================================
// VALIDATE EXECUTION CONTEXT
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

// =============================================================
// VALIDATE PARAMETERS
// =============================================================

if !(_this isEqualType []) exitWith {false};

if (count _this != 2) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_object", objNull, [objNull]]
];

if (isNull _unit || {isNull _object}) exitWith {false};

if (!isPlayer _unit || {!alive _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

if (!alive _object) exitWith {false};

// =============================================================
// VALIDATE SENDER
// =============================================================

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {false};

if ((owner _unit) != _sender) exitWith {false};

// =============================================================
// VALIDATE REGISTERED OBJECT
// =============================================================

private _registeredObjects = localNamespace getVariable ["ASX_transferableBuildObjects", []];

// Remove deleted objects from the registry
_registeredObjects = _registeredObjects select {
    !isNull _x
};

localNamespace setVariable ["ASX_transferableBuildObjects", _registeredObjects];

if !(_object in _registeredObjects) exitWith {false};

// =============================================================
// VALIDATE DISTANCE
// =============================================================

private _dimensions = _object call BIS_fnc_boundingBoxDimensions;

private _maximumDistance = ((_dimensions select 1) + 2) max 5;

// Allow a small tolerance for network position differences
_maximumDistance = _maximumDistance + 2;

if ((_unit distance _object) > _maximumDistance) exitWith {false};

// =============================================================
// VALIDATE OBJECT STATE
// =============================================================

private _attachedTo = attachedTo _object;

if (!isNull _attachedTo && {_attachedTo != _unit}) exitWith {false};

if ((crew _object) findIf {alive _x} >= 0) exitWith {false};

// =============================================================
// TRANSFER OWNERSHIP
// =============================================================

if ((owner _object) isEqualTo _sender) exitWith {true};

private _success = _object setOwner _sender;

if (_success) then {

    [
        format [
            "Construction ownership transferred: %1 | Player: %2 | Owner: %3.",
            typeOf _object,
            name _unit,
            _sender
        ],
        "DEBUG",
        "NETWORK"
    ] call ASX_fnc_log;
};

_success