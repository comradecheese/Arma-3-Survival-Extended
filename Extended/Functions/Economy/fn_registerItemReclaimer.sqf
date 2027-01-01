/* ----------------------------------------------------------------------------
Function: ASX_fnc_registerItemReclaimer

Description:
    Registers an item reclaimer and creates its server-owned
    inventory container.

Parameters:
    0: _unit   : OBJECT - Purchasing player
    1: _object : OBJECT - Item reclaimer

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_registerItemReclaimer";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_object", objNull, [objNull]]
];

if (isNull _unit || {isNull _object}) exitWith {false};

if (!isPlayer _unit || {!alive _object}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

if ((owner _object) != _sender) exitWith {false};

if ((typeOf _object) != "Land_GarbageContainer_open_F") exitWith {false};

if !(_object getVariable ["ASX_buildPurchaseProcessed", false]) exitWith {
    ["Item reclaimer registration rejected: unregistered construction object.", "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// PREVENT DUPLICATE REGISTRATION
// =============================================================

private _reclaimers = localNamespace getVariable "ASX_itemReclaimers";

private _objectID = netId _object;

if (_objectID in ["", "0:0"]) exitWith {false};

if (_objectID in _reclaimers) exitWith {true};

// =============================================================
// CREATE STORAGE CONTAINER
// =============================================================

private _storageBox = "Box_NATO_Ammo_F" createVehicle (getPosATL _object);

if (isNull _storageBox) exitWith {false};

clearItemCargoGlobal _storageBox;
clearBackpackCargoGlobal _storageBox;
clearWeaponCargoGlobal _storageBox;
clearMagazineCargoGlobal _storageBox;

_storageBox hideObjectGlobal true;

_storageBox allowDamage false;

_storageBox attachTo [_object, [0, 0, 0]];

// =============================================================
// REGISTER RECLAIMER
// =============================================================

_reclaimers set [_objectID, [_object, _storageBox]];

_object setVariable ["BLWK_reclaimBox", _storageBox, true];

// =============================================================
// DISTRIBUTE INTERACTION ACTIONS
// =============================================================

[_object] remoteExecCall [
    "BLWK_fnc_itemReclaimer_addActions",
    BLWK_allClientsTargetID,
    _object
];

[format ["Registered item reclaimer: %1.", _objectID], "INFO", "ECONOMY"] call ASX_fnc_log;

true