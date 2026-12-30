#include "..\..\Headers\Build Objects Properties Defines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_purchaseObject

Description:
	Creates the object purchased from the shop

	Executed from "BLWK_fnc_shop_purchaseForSelf" under the
	 "theCrateShopDialogsupports_purchaseForSelfButton" class.
	And from "theCrateShopDialogbuildableObjects_purchaseForSelfButton" class.

	Both classes are located in headers\descriptionEXT\GUI\shopGUI.hpp

Parameters:
	0: _className : <STRING> - The className of the object so that it can be referenced in BLWK_buildableObjectsHash
	1: _free : <BOOL> - Is this item free or not?

Returns:
	NOTHING

Examples:
    (begin example)
		["someClass"] spawn BLWK_fnc_purchaseObject;
    (end)

Author(s):
	Ansible2 // Cipher
    Modified by: comradecheese
---------------------------------------------------------------------------- */
if (!hasInterface OR {!canSuspend}) exitWith {};

params [
    "_className",
    ["_free", false],
    ["_poolDelivery", [], [[]]]
];

// =============================================================
// POOL DELIVERY CALLBACK
// =============================================================

private _reportPoolResult = {

    params [
        ["_delivered", false, [true]],
        ["_object", objNull, [objNull]]
    ];

    if (count _poolDelivery isEqualTo 2) then {

        [
            _poolDelivery select 0,
            _poolDelivery select 1,
            _delivered,
            _object
        ] call ASX_fnc_finishPoolWithdrawal;
    };
};

if (count _poolDelivery isEqualTo 2 && {!isNil "BLWK_heldObject"}) exitWith {

    ["You cannot carry two objects at once."] call KISKA_fnc_errorNotification;

    [false] call _reportPoolResult;
};

// =============================================================
// VALIDATE CONSTRUCTION CLASS
// =============================================================

private _propertiesArray = BLWK_buildableObjectsHash getOrDefault [toLowerANSI _className, []];

if (_propertiesArray isEqualTo []) exitWith {

    ["Invalid construction item."] call KISKA_fnc_errorNotification;

    [false] call _reportPoolResult;
};

private _price = _propertiesArray select PRICE;

// =============================================================
// PREFIX EVENT
// =============================================================

private _doExit = false;
private _refund = true;

private _prefixFunction = [_className, true] call BLWK_fnc_getBuildEvent_onPurchasedPrefix;

if !(_prefixFunction isEqualTo {}) then {
    [_className, _propertiesArray] call _prefixFunction;
};

// Cancel without refunding an unpaid purchase
if (_doExit) exitWith {
    [false] call _reportPoolResult;
};

// =============================================================
// VALIDATE AND DEDUCT POINTS
// =============================================================

private _paymentSuccessful = _free;

if (!_free) then {
    isNil {
        private _currentPoints = missionNamespace getVariable ["BLWK_playerKillPoints", 0];

        if (_price >= 0 && {_currentPoints >= _price}) then {
            if (_price isEqualTo 0) then {
                _paymentSuccessful = true;
            } else {
                _paymentSuccessful = [_price] call BLWK_fnc_subtractPoints;
            };
        };
    };
};

if (!_paymentSuccessful) exitWith {

    ["You do not have enough points for this item."] call KISKA_fnc_errorNotification;

    [false] call _reportPoolResult;
};

// =============================================================
// CREATE PURCHASED OBJECT
// =============================================================

private _purchasedObject = objNull;

if (_propertiesArray select HAS_AI) then {
    private _vehicleArray = [[0, 0, 300], 0, _className, BLUFOR] call BIS_fnc_spawnVehicle;

    _purchasedObject = _vehicleArray param [0, objNull];
} else {
    _purchasedObject = _className createVehicle [0, 0, 0];
};

// =============================================================
// HANDLE FAILED PURCHASE
// =============================================================

if (isNull _purchasedObject) exitWith {

    if (!_free && {_price > 0}) then {
        [_price] call BLWK_fnc_addPoints;
    };

    ["Failed to create purchased construction item."] call KISKA_fnc_errorNotification;

    [format ["Failed to create construction object: %1.", _className], "ERROR", "ECONOMY"] call ASX_fnc_log;

    [false] call _reportPoolResult;
};

// =============================================================
// OBJECT PROPERTIES
// =============================================================

if (_propertiesArray select INDESTRUCTABLE) then {
    _purchasedObject allowDamage false;

    [_purchasedObject] call BLWK_fnc_addAllowDamageEH;

    if (BLWK_ACELoaded) then {
        _purchasedObject setVariable ["ace_cookoff_enable", false];
    };
};

// =============================================================
// REGISTER CONSTRUCTION PURCHASE OR POOL DELIVERY
// =============================================================

if (_poolDelivery isEqualTo []) then {

    [player, _purchasedObject, _free] remoteExecCall ["ASX_fnc_recordBuildPurchase", 2];

} else {

    [true, _purchasedObject] call _reportPoolResult;
};

// close the shop dialog
closeDialog 0;

if !(_propertiesArray select KEEP_INVENTORY) then {
	clearItemCargoGlobal _purchasedObject;
	clearWeaponCargoGlobal _purchasedObject;
	clearMagazineCargoGlobal _purchasedObject;
	clearBackpackCargoGlobal _purchasedObject;
};

// attach object to player
[_purchasedObject,player,true] spawn BLWK_fnc_pickupObject;
sleep 1;
[_purchasedObject] call BLWK_fnc_addBuildableObjectActions; // give local player object actions


if (_propertiesArray select DETECT_COLLISION) then {
	_purchasedObject setVariable ["BLWK_collisionObject",true,BLWK_theAIHandlerOwnerID];
};


// postfix event
[_purchasedObject] call BLWK_fnc_buildEvent_onPurchasedPostfix;


/*
	Due to network issues with setOwner
	 objects that are too quickly manipulated by other players after being set down
	 by the intial purchaser will vanish/teleport to [0,0,0]

	Have to wait about 10 seconds after being set down for things to "sync up"
*/
waitUntil {
	if !(_purchasedObject getVariable "BLWK_objectPickedUp") exitWith {true};
	if !(alive _purchasedObject) exitWith {true};
	sleep 1;
	false
};

sleep 10;

if (!isNull _purchasedObject) then {
	// give remote players the ability to manipulate the object
	[_purchasedObject] remoteExec ["BLWK_fnc_buildItemPurchasedEvent_remote",-clientOwner,(netId _purchasedObject) + "_purchasedEvent"];
	[_purchasedObject] call BLWK_fnc_addRemoveRemotePurchaseEvent;

	// postNetwork event
	[_purchasedObject] call BLWK_fnc_buildEvent_onPurchasedPostNetwork;
};


nil
