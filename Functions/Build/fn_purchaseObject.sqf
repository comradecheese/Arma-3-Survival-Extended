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
    ["_poolDelivery", [], [[]]],
    ["_buildDelivery", "", [""]]
];

private _personalDelivery = _buildDelivery != "";

private _pendingBuild = localNamespace getVariable ["ASX_pendingBuildPurchase", []];

if (_personalDelivery && {
    _pendingBuild isEqualTo [] ||
    {(_pendingBuild select 2) != _buildDelivery} ||
    {(_pendingBuild select 4) != "DELIVERING"} ||
    {(_pendingBuild select 0) != toLowerANSI _className}
}) exitWith {};

if (_free && {!_personalDelivery} && {count _poolDelivery != 2}) exitWith {};

// =============================================================
// DELIVERY CALLBACK
// =============================================================

private _reportDeliveryResult = {

    params [
        ["_delivered", false, [true]],
        ["_object", objNull, [objNull]]
    ];

    if (_personalDelivery) then {

        [_buildDelivery, _delivered, _object] call ASX_fnc_finishBuildPurchase;

    } else {

        if (count _poolDelivery isEqualTo 2) then {

            [
                _poolDelivery select 0,
                _poolDelivery select 1,
                _delivered,
                _object
            ] call ASX_fnc_finishPoolWithdrawal;
        };
    };
};

if (!alive player || {!isNil "BLWK_heldObject"}) exitWith {

    ["You cannot receive this construction item right now."] call KISKA_fnc_errorNotification;

    [false] call _reportDeliveryResult;
};

if (_personalDelivery && {player != (_pendingBuild select 3)}) exitWith {

    [false] call _reportDeliveryResult;
};

if (count _poolDelivery isEqualTo 2 && {!(_pendingBuild isEqualTo [])}) exitWith {

    [false] call _reportDeliveryResult;
};

// =============================================================
// VALIDATE CONSTRUCTION CLASS
// =============================================================

private _propertiesArray = BLWK_buildableObjectsHash getOrDefault [toLowerANSI _className, []];

if (_propertiesArray isEqualTo []) exitWith {

    ["Invalid construction item."] call KISKA_fnc_errorNotification;

    [false] call _reportDeliveryResult;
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
    [false] call _reportDeliveryResult;
};

// =============================================================
// REQUEST SERVER AUTHORISATION
// =============================================================

if (!_free) exitWith {

    [_className, _price] call ASX_fnc_submitBuildPurchase;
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

    ["Failed to create purchased construction item."] call KISKA_fnc_errorNotification;

    [format ["Failed to create construction object: %1.", _className], "ERROR", "ECONOMY"] call ASX_fnc_log;

    [false] call _reportDeliveryResult;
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

private _registrationSuccessful = true;

if (_personalDelivery) then {

    // Stage the object until the server has registered it.
    _purchasedObject attachTo [player, _propertiesArray select ATTACHMENT_COORDS];
    _purchasedObject setDir (_propertiesArray select ROTATION);

    waitUntil {

        sleep 0.1;

        !(netId _purchasedObject in ["", "0:0"]) ||
        {isNull _purchasedObject}
    };

    [true, _purchasedObject] call _reportDeliveryResult;

    private _nextRetry = diag_tickTime + 5;

    waitUntil {

        sleep 0.1;

        private _state = localNamespace getVariable ["ASX_pendingBuildPurchase", []];

        if (_state isEqualTo []) exitWith {true};

        if ((_state select 2) != _buildDelivery) exitWith {true};

        if ((_state select 4) in ["REGISTERED", "UNCONFIRMED"]) exitWith {true};

        if (diag_tickTime >= _nextRetry) then {

            [] call ASX_fnc_submitBuildPurchase;

            _nextRetry = diag_tickTime + 5;
        };

        false
    };

    private _state = localNamespace getVariable ["ASX_pendingBuildPurchase", []];

    _registrationSuccessful = !(_state isEqualTo []) &&
        {(_state select 2) isEqualTo _buildDelivery} &&
        {(_state select 4) isEqualTo "REGISTERED"};

} else {

    [true, _purchasedObject] call _reportDeliveryResult;
};

if (!_registrationSuccessful) exitWith {

    if (!isNull _purchasedObject) then {

        detach _purchasedObject;
    };

    ["Construction delivery could not be confirmed.", "ERROR", "ECONOMY"] call ASX_fnc_log;
};

if (isNull _purchasedObject) exitWith {

    if (_personalDelivery) then {

        localNamespace setVariable ["ASX_pendingBuildPurchase", []];
    };
};

// close the shop dialog
closeDialog 0;

if !(_propertiesArray select KEEP_INVENTORY) then {
	clearItemCargoGlobal _purchasedObject;
	clearWeaponCargoGlobal _purchasedObject;
	clearMagazineCargoGlobal _purchasedObject;
	clearBackpackCargoGlobal _purchasedObject;
};

// =============================================================
// ACTIVATE CONSTRUCTION OBJECT
// =============================================================

private _canPickup = alive player && {isNil "BLWK_heldObject"};

if (_personalDelivery) then {

    _canPickup = _canPickup && {player isEqualTo (_pendingBuild select 3)};
};

if (_canPickup) then {

    [_purchasedObject, player, true] spawn BLWK_fnc_pickupObject;

    sleep 1;

} else {

    detach _purchasedObject;

    [_purchasedObject, false] remoteExecCall [
        "BLWK_fnc_registerObjectPickup",
        BLWK_allClientsTargetId,
        _purchasedObject
    ];
};

[_purchasedObject] call BLWK_fnc_addBuildableObjectActions;

if (_personalDelivery) then {

    localNamespace setVariable ["ASX_pendingBuildPurchase", []];
};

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
	if !(_purchasedObject getVariable ["BLWK_objectPickedUp", false]) exitWith {true};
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
