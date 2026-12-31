/* ----------------------------------------------------------------------------
Function: BLWK_fnc_spinRandomWeaponBox

Description:
	Performs the "animation" for the box and handles 
	 creating and deleting the weapon.
	
	Executed from the action added in "BLWK_fnc_addWeaponBoxSpinAction"
	
Parameters:
	NONE

Returns:
	NOTHING

Examples:
    (begin example)

		[] spawn BLWK_fnc_spinRandomWeaponBox;

    (end)

Author(s):
	Hilltop(Willtop) & omNomios,
	Modified by: Ansible2 // Cipher // comradecheese
---------------------------------------------------------------------------- */
// CIPHER COMMENT: might be worth just passing the box as an arguement instead
//  of using the global var synced over the network. It would already be available in the
//  action 
#define SLEEP_TIME 0.1
#define NUMBER_OF_FRAMES 25

// =============================================================
// VALIDATE EXECUTION
// =============================================================

if (!isServer || {!canSuspend}) exitWith {};

params [
    ["_box", objNull, [objNull]],
    ["_transactionKey", "", [""]]
];

// =============================================================
// VALIDATE AUTHORISED SPIN
// =============================================================

private _authorised = false;

isNil {

    private _pending = localNamespace getVariable ["ASX_pendingBoxSpin", []];

    if (_pending isEqualTo [_box, _transactionKey]) then {

        localNamespace setVariable ["ASX_pendingBoxSpin", []];

        _authorised = true;
    };
};

if (!_authorised) exitWith {
    ["Unauthorised weapon box spin rejected.", "WARN", "ECONOMY"] call ASX_fnc_log;
};

// =============================================================
// VALIDATE SERVICE AVAILABILITY
// =============================================================

private _refund = {

    params ["_message"];

    [
        _transactionKey,
        "REFUNDED",
        _message
    ] call (localNamespace getVariable "ASX_completeWeaponBoxDelivery");

    missionNamespace setVariable ["BLWK_randomWeaponBoxInUse", false, true];
};

if (isNull _box || {!alive _box}) exitWith {

    ["Weapon box unavailable. Payment refunded."] call _refund;
};

private _possibleWeapons = (missionNamespace getVariable ["BLWK_loot_weaponClasses", []]) select {

    (_x isEqualType "") && {isClass (configFile >> "CfgWeapons" >> _x)}
};

if (_possibleWeapons isEqualTo []) exitWith {

    ["No weapons available. Payment refunded."] call _refund;
};

// =============================================================
// CREATE WEAPON HOLDER
// =============================================================

private _boxPosition = getPosATL _box;

private _boxDirection = vectorDir _box;

private _boxUp = vectorUp _box;

private _weaponHolder = createVehicle [
    "GroundWeaponHolder_scripted",
    _boxPosition,
    [],
    0,
    "CAN_COLLIDE"
];

if (isNull _weaponHolder) exitWith {

    ["Weapon holder creation failed. Payment refunded."] call _refund;
};

_weaponHolder enableSimulationGlobal false;

// =============================================================
// ANIMATE WEAPON BOX
// =============================================================

private _increment = 1 / NUMBER_OF_FRAMES;

private _delivered = false;

for "_i" from 1 to NUMBER_OF_FRAMES do {

    if (isNull _weaponHolder) exitWith {};

    private _tempWeapon = selectRandom _possibleWeapons;

    _weaponHolder addWeaponCargoGlobal [_tempWeapon, 1];

    private _weaponHolderPosition = getPosATLVisual _weaponHolder;

    _weaponHolder setPosATL [
        _boxPosition select 0,
        _boxPosition select 1,
        (_weaponHolderPosition select 2) + _increment
    ];

    sleep SLEEP_TIME;

    if (isNull _weaponHolder) exitWith {};

    if (_i isEqualTo NUMBER_OF_FRAMES) exitWith {

        private _ammoArray = getArray (
            configFile >> "CfgWeapons" >> _tempWeapon >> "magazines"
        );

        if !(_ammoArray isEqualTo []) then {

            _weaponHolder addMagazineCargoGlobal [selectRandom _ammoArray, 1];
        };

        _delivered = !((weaponCargo _weaponHolder) isEqualTo []);

        _weaponHolder enableSimulationGlobal true;
    };

    clearWeaponCargoGlobal _weaponHolder;
};

// =============================================================
// FINALISE DELIVERY
// =============================================================

if (!_delivered) exitWith {

    [
        _transactionKey,
        "UNCONFIRMED",
        "Weapon box delivery could not be confirmed."
    ] call (localNamespace getVariable "ASX_completeWeaponBoxDelivery");

    if (!isNull _weaponHolder) then {

        deleteVehicle _weaponHolder;
    };

    missionNamespace setVariable ["BLWK_randomWeaponBoxInUse", false, true];
};

[
    _transactionKey,
    "DELIVERED",
    "Your random weapon is ready."
] call (localNamespace getVariable "ASX_completeWeaponBoxDelivery");

// =============================================================
// WAIT FOR COLLECTION
// =============================================================

sleep 10;

if (!isNull _weaponHolder) then {

    if ((weaponCargo _weaponHolder) isEqualTo []) then {

        deleteVehicle _weaponHolder;

    } else {

        _weaponHolder enableSimulationGlobal false;

        for "_i" from 1 to NUMBER_OF_FRAMES do {

            if (isNull _weaponHolder) exitWith {};

            _weaponHolder setPosATL (
                (getPosATLVisual _weaponHolder) vectorDiff [0, 0, _increment]
            );

            _weaponHolder setVectorDirAndUp [_boxDirection, _boxUp];

            sleep SLEEP_TIME;
        };

        if (!isNull _weaponHolder) then {

            deleteVehicle _weaponHolder;
        };
    };
};

// =============================================================
// RELEASE WEAPON BOX
// =============================================================

missionNamespace setVariable ["BLWK_randomWeaponBoxInUse", false, true];