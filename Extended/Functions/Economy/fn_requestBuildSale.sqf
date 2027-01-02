#include "..\..\..\Headers\Build Objects Properties Defines.hpp"

/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestBuildSale

Description:
    Validates and processes the sale of a construction object.

Parameters:
    0: _unit   : OBJECT - Player requesting the sale
    1: _object : OBJECT - Construction object being sold

Returns:
    BOOL - Whether the request was accepted
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestBuildSale";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP) exitWith {false};

if (canSuspend) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_object", objNull, [objNull]]
];

if (isNull _unit || {isNull _object}) exitWith {false};

if (!isPlayer _unit || {!alive _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {false};

if ((owner _unit) != _sender) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

private _reject = {
    params ["_message"];

    [_message] remoteExecCall ["KISKA_fnc_errorNotification", _sender];

    false
};

// =============================================================
// VALIDATE CONSTRUCTION OBJECT
// =============================================================

if (_object isEqualTo (missionNamespace getVariable ["BLWK_mainCrate", objNull])) exitWith {false};

if (_object isEqualTo (missionNamespace getVariable ["BLWK_randomWeaponBox", objNull])) exitWith {false};

if !(_object getVariable ["ASX_buildPurchaseProcessed", false]) exitWith {
    ["This construction item is not registered with the economy."] call _reject
};

if (_object getVariable ["ASX_buildSalePending", false]) exitWith {false};

if (!alive _object) exitWith {
    ["Destroyed construction items cannot be sold."] call _reject
};

private _attachedTo = attachedTo _object;

if (!isNull _attachedTo && {_attachedTo != _unit}) exitWith {
    ["Another player is carrying this item."] call _reject
};

private _actionDistance = (((_object call BIS_fnc_boundingBoxDimensions) select 1) + 2) max 5;

if ((_unit distance _object) > _actionDistance && {_attachedTo != _unit}) exitWith {
    ["You are too far away from the construction item."] call _reject
};

if ((crew _object findIf {isPlayer _x}) >= 0) exitWith {
    ["An occupied vehicle cannot be sold."] call _reject
};

// =============================================================
// RETRIEVE SALE VALUE
// =============================================================

private _className = toLowerANSI (typeOf _object);

private _properties = BLWK_buildableObjectsHash getOrDefault [_className, []];

if (_properties isEqualTo []) exitWith {false};

private _onSoldCode = getText (missionConfigFile >> "BLWK_buildableItems" >> typeOf _object >> "onSold");

private _isReclaimer = typeOf _object isEqualTo "Land_GarbageContainer_open_F";

if (toLowerANSI (typeOf _object) isEqualTo "c_idap_supplycrate_f") exitWith {

    ["Shops cannot be sold."] call _reject
};

if (_onSoldCode != "" && {!_isReclaimer}) exitWith {
    ["This item requires its original special sale handler."] call _reject
};

private _originalPrice = _properties select PRICE;

if !([_originalPrice] call ASX_fnc_isValidPointAmount) exitWith {
    ["Invalid construction resale price."] call _reject
};

private _resalePercentage = getNumber (missionConfigFile >> "ASX_Settings" >> "constructionResalePercentage");

_resalePercentage = (_resalePercentage max 0) min 100;

private _salePrice = round (_originalPrice * (_resalePercentage / 100));

private _creditASX = _object getVariable ["ASX_buildPurchaseDebited", false];

// =============================================================
// VALIDATE RESALE ELIGIBILITY
// =============================================================

if (!_creditASX) then {

    _salePrice = 0;

    [format ["Construction item %1 was not charged to ASX. Resale value set to zero.", _className], "DEBUG", "ECONOMY"] call ASX_fnc_log;
};


private _saleID = (localNamespace getVariable ["ASX_nextBuildSaleID", 0]) + 1;

localNamespace setVariable ["ASX_nextBuildSaleID", _saleID];

private _objectID = netId _object;

// =============================================================
// ITEM RECLAIMER INVENTORY
// =============================================================

private _reclaimerBox = objNull;

private _reclaimSuccessful = true;

if (_isReclaimer) then {

    private _reclaimers = localNamespace getVariable "ASX_itemReclaimers";

    private _entry = _reclaimers getOrDefault [netId _object, []];

    _reclaimerBox = _entry param [1, objNull];

    if (isNull _reclaimerBox) then {

        _reclaimSuccessful = false;

    } else {

        _reclaimerBox lockInventory true;

        _reclaimSuccessful = [_unit, _object] call ASX_fnc_requestItemReclaim;

        if (!_reclaimSuccessful) then {
            _reclaimerBox lockInventory false;
        };
    };
};

// =============================================================
// VALIDATE INVENTORY RECLAMATION
// =============================================================

if (!_reclaimSuccessful) exitWith {

    [format [
        "Construction sale rejected: inventory reclamation failed for %1.",
        _objectID
    ], "WARN", "ECONOMY"] call ASX_fnc_log;

    ["Failed to reclaim the item's inventory."] call _reject
};

// =============================================================
// LOCK TRANSACTION
// =============================================================

_object setVariable ["ASX_buildSalePending", true];

// =============================================================
// REMOVE OBJECT AND CONFIRM SALE
// =============================================================

[_object, _objectID, _unit, _uid, _sender, _saleID, _salePrice, _creditASX, _className, _reclaimerBox] spawn {

    params ["_object", "_objectID", "_unit", "_uid", "_sender", "_saleID", "_salePrice", "_creditASX", "_className", "_reclaimerBox"];

    deleteVehicle _object;

    private _timeout = diag_tickTime + 10;

    waitUntil {
        sleep 0.1;

        isNull _object || {diag_tickTime >= _timeout}
    };

    if (!isNull _object) exitWith {
        _object setVariable ["ASX_buildSalePending", false];

        if (!isNull _reclaimerBox) then {
            _reclaimerBox lockInventory false;
        };

        [format ["Construction sale %1 failed: object deletion timed out.", _saleID], "ERROR", "ECONOMY"] call ASX_fnc_log;

        if (!isNull _unit && {owner _unit isEqualTo _sender}) then {
            ["Construction sale failed."] remoteExecCall ["KISKA_fnc_errorNotification", _sender];
        };
    };

    // =============================================================
    // CLEAN UP ITEM RECLAIMER
    // =============================================================

    if (!isNull _reclaimerBox) then {

        deleteVehicle _reclaimerBox;

        private _reclaimers = localNamespace getVariable "ASX_itemReclaimers";

        _reclaimers deleteAt _objectID;

        [format ["Removed item reclaimer registration: %1.", _objectID], "DEBUG", "ECONOMY"] call ASX_fnc_log;
    };

    // =============================================================
    // CREDIT ASX ACCOUNT
    // =============================================================

    if (_creditASX && {_salePrice > 0}) then {
        isNil {
            private _accounts = localNamespace getVariable "ASX_playerAccounts";

            private _account = _accounts getOrDefault [
                _uid,
                createHashMapFromArray [
                    ["balance", missionNamespace getVariable ["BLWK_startingKillPoints", 0]],
                    ["totalEarned", 0],
                    ["totalSpent", 0]
                ],
                true
            ];

            private _previousBalance = _account get "balance";
            private _newBalance = _previousBalance + _salePrice;

            _account set ["balance", _newBalance];

            _account set ["totalEarned", (_account get "totalEarned") + _salePrice];

            [
                _uid,
                "BUILD_SALE",
                str _saleID,
                "COMMITTED",
                _salePrice,
                0,
                _className
            ] call (localNamespace getVariable "ASX_appendTransaction");

            private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

            if (!isNull _unit && {owner _unit isEqualTo _sender} && {getPlayerUID _unit isEqualTo _uid}) then {
                [_newBalance, _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];
            };
        };
    } else {
        if (_salePrice > 0) then {
            [format ["Sale %1 completed without ASX credit: original purchase not debited from ASX.", _saleID], "WARN", "ECONOMY"] call ASX_fnc_log;
        };
    };

    // =============================================================
    // CONFIRM SALE TO CLIENT
    // =============================================================

    if (!isNull _unit && {owner _unit isEqualTo _sender} && {getPlayerUID _unit isEqualTo _uid}) then {
        [_saleID, _uid, _objectID, _salePrice] remoteExecCall ["ASX_fnc_receiveBuildSale", _sender];
    };

    [format ["Construction sale %1 completed. Object: %2 | Resale value: %3.", _saleID, _className, _salePrice], "INFO", "ECONOMY"] call ASX_fnc_log;
};

true