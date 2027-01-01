/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestItemReclaim

Description:
    Validates an item reclamation request, calculates the
    reward and credits the community account.

Parameters:
    0: _unit   : OBJECT - Requesting player
    1: _object : OBJECT - Item reclaimer

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestItemReclaim";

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

if (!isPlayer _unit || {!alive _unit}) exitWith {false};

if (!alive _object) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _reject = {
    params ["_message"];

    [_message] remoteExecCall ["KISKA_fnc_errorNotification", _sender];

    false
};

if ((_unit distance _object) > 3 && {attachedTo _object != _unit}) exitWith {
    ["You are too far away from the item reclaimer."] call _reject
};

if (_object getVariable ["ASX_buildSalePending", false]) exitWith {false};

// =============================================================
// VALIDATE REGISTERED RECLAIMER
// =============================================================

private _reclaimers = localNamespace getVariable "ASX_itemReclaimers";

private _entry = _reclaimers getOrDefault [netId _object, []];

if (_entry isEqualTo []) exitWith {
    ["This item reclaimer is not registered."] call _reject
};

_entry params ["_registeredObject", "_storageBox"];

if (_registeredObject != _object || {isNull _storageBox}) exitWith {false};

if (!local _storageBox) exitWith {false};

// =============================================================
// RETRIEVE RECLAMATION PRICES
// =============================================================

private _rates = [
    missionNamespace getVariable ["BLWK_IRP_weapons", -1],
    missionNamespace getVariable ["BLWK_IRP_magazines", -1],
    missionNamespace getVariable ["BLWK_IRP_items", -1],
    missionNamespace getVariable ["BLWK_IRP_backpacks", -1]
];

if ((_rates findIf {
    !(_x isEqualType 0) || {!finite _x} || {_x < 0}
}) >= 0) exitWith {
    ["Invalid item reclamation prices.", "ERROR", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// FIND INVENTORY CONTAINERS
// =============================================================

private _containers = [_storageBox];

private _index = 0;

while {_index < count _containers} do {

    private _container = _containers select _index;

    {
        private _nestedContainer = _x select 1;

        if (!isNull _nestedContainer) then {
            _containers pushBackUnique _nestedContainer;
        };

    } forEach (everyContainer _container);

    _index = _index + 1;
};

// =============================================================
// COUNT INVENTORY
// =============================================================

private _weaponCount = 0;
private _magazineCount = 0;
private _itemCount = 0;
private _backpackCount = 0;

{
    private _container = _x;

    _itemCount = _itemCount + count (itemCargo _container);

    _magazineCount = _magazineCount + count (magazineCargo _container);

    _backpackCount = _backpackCount + count (backpackCargo _container);

    {
        private _weapon = _x;

        _weaponCount = _weaponCount + 1;

        // Weapon attachments
        {
            if ((_weapon param [_x, ""]) != "") then {
                _itemCount = _itemCount + 1;
            };

        } forEach [1, 2, 3, 6];

        // Loaded magazines
        {
            if !((_weapon param [_x, []]) isEqualTo []) then {
                _magazineCount = _magazineCount + 1;
            };

        } forEach [4, 5];

    } forEach (weaponsItemsCargo _container);

} forEach _containers;

// =============================================================
// CALCULATE REWARD
// =============================================================

_rates params [
    "_weaponRate",
    "_magazineRate",
    "_itemRate",
    "_backpackRate"
];

private _totalPoints = round (
    (_weaponCount * _weaponRate) +
    (_magazineCount * _magazineRate) +
    (_itemCount * _itemRate) +
    (_backpackCount * _backpackRate)
);

// =============================================================
// HANDLE EMPTY INVENTORY
// =============================================================

private _totalItems = _weaponCount + _magazineCount + _itemCount + _backpackCount;

if (_totalItems isEqualTo 0) exitWith {
    ["No items to reclaim."] remoteExecCall ["KISKA_fnc_notification", _sender];

    true
};

// =============================================================
// CLEAR INVENTORY
// =============================================================

clearItemCargoGlobal _storageBox;
clearBackpackCargoGlobal _storageBox;
clearWeaponCargoGlobal _storageBox;
clearMagazineCargoGlobal _storageBox;

// =============================================================
// CREDIT COMMUNITY ACCOUNT
// =============================================================

private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

private _legacyCommunityPoints = missionNamespace getVariable ["BLWK_communityKillPoints", 0];

_communityPoints = _communityPoints + _totalPoints;

_legacyCommunityPoints = _legacyCommunityPoints + _totalPoints;

localNamespace setVariable ["ASX_communityPoints", _communityPoints];

missionNamespace setVariable ["BLWK_communityKillPoints", _legacyCommunityPoints, true];

[
    getPlayerUID _unit,
    "ITEM_RECLAIM",
    netId _object,
    "COMMITTED",
    0,
    _totalPoints,
    format ["Reclaimed %1 items", _totalItems]
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SYNCHRONISE CLIENTS
// =============================================================

[_communityPoints] remoteExecCall [
    "ASX_fnc_receiveCommunityBalance",
    BLWK_allClientsTargetID
];

[format ["Items reclaimed for %1 community points.", _totalPoints]] remoteExecCall [
    "KISKA_fnc_notification",
    _sender
];

// =============================================================
// LOG TRANSACTION
// =============================================================

[format [
    "Reclaimed items | Player: %1 | Weapons: %2 | Magazines: %3 | Items: %4 | Backpacks: %5 | Reward: %6 | Community: %7.",
    name _unit,
    _weaponCount,
    _magazineCount,
    _itemCount,
    _backpackCount,
    _totalPoints,
    _communityPoints
], "INFO", "ECONOMY"] call ASX_fnc_log;

true