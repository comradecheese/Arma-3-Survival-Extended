/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestServicePurchase

Description:
    Validates and processes mission service purchases.

Parameters:
    0: _unit      : OBJECT - Purchasing player
    1: _service   : STRING - Service type
    2: _quote     : NUMBER - Expected service price
    3: _requestID : STRING - Transaction identifier

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestServicePurchase";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_service", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]]
];

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

if !(_service in ["HEAL", "WEAPON_BOX"]) exitWith {false};

if (!finite _quote || {_quote < 0}) exitWith {false};

if (_requestID isEqualTo "" || {count _requestID > 128}) exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

// =============================================================
// CHECK PREVIOUS TRANSACTION
// =============================================================

private _receipts = localNamespace getVariable "ASX_servicePurchaseReceipts";

private _transactionKey = format ["%1:%2", _uid, _requestID];

private _receipt = _receipts getOrDefault [_transactionKey, []];

if !(_receipt isEqualTo []) exitWith {

    if !((_receipt select [0, 3]) isEqualTo [_service, _quote, _requestID]) exitWith {false};

    _receipt remoteExecCall ["ASX_fnc_receiveServicePurchase", _sender];

    _receipt select 3
};

// =============================================================
// RETRIEVE SERVER PRICE AND SERVICE OBJECT
// =============================================================

private _price = -1;

private _serviceObject = objNull;

switch (_service) do {

    case "HEAL": {

        _price = missionNamespace getVariable ["BLWK_pointsForHeal", -1];

        _serviceObject = missionNamespace getVariable ["BLWK_mainCrate", objNull];
    };

    case "WEAPON_BOX": {

        _price = getNumber (missionConfigFile >> "ASX_Settings" >> "weaponBoxSpinCost");

        _serviceObject = missionNamespace getVariable ["BLWK_randomWeaponBox", objNull];
    };
};

// =============================================================
// VALIDATE TRANSACTION
// =============================================================

private _accounts = localNamespace getVariable "ASX_playerAccounts";

private _account = _accounts getOrDefault [_uid, createHashMap];

private _message = "";

private _success = false;

call {

    if (!alive _unit) exitWith {
        _message = "You cannot purchase this service while dead.";
    };

    if (isNull _serviceObject || {!alive _serviceObject}) exitWith {
        _message = "This service is unavailable.";
    };

    if ((_unit distance _serviceObject) > 3) exitWith {
        _message = "You are too far away from this service.";
    };

    if (!finite _price || {_price < 0} || {_price != _quote}) exitWith {
        _message = "Service price mismatch.";
    };

    if !(_uid in _accounts) exitWith {
        _message = "Player economy account not found.";
    };

    if ((_account get "balance") < _price) exitWith {
        _message = "Insufficient ASX personal points.";
    };

    if (_service isEqualTo "HEAL" && {damage _unit isEqualTo 0} && {!(missionNamespace getVariable ["BLWK_ACELoaded", false])}) exitWith {
        _message = "You have no damage to heal.";
    };

    if (_service isEqualTo "WEAPON_BOX") then {

        if (missionNamespace getVariable ["BLWK_randomWeaponBoxInUse", false]) then {
            _message = "The random weapon box is already in use.";
        };

        if ((missionNamespace getVariable ["BLWK_loot_weaponClasses", []]) isEqualTo []) then {
            _message = "No weapons are available.";
        };
    };

    if (_message != "") exitWith {};

    // =============================================================
    // DEBIT ACCOUNT
    // =============================================================

    private _previousBalance = _account get "balance";

    _account set ["balance", _previousBalance - _price];

    _account set ["totalSpent", (_account get "totalSpent") + _price];

    // =============================================================
    // RESERVE WEAPON BOX
    // =============================================================

    if (_service isEqualTo "WEAPON_BOX") then {

        missionNamespace setVariable ["BLWK_randomWeaponBoxInUse", true, true];

        localNamespace setVariable ["ASX_pendingBoxSpin", [_serviceObject, _transactionKey]];
    };

    _success = true;

    _message = format ["Service purchased for %1 points.", _price];
};

// =============================================================
// RECORD TRANSACTION RECEIPT
// =============================================================

_receipt = [_service, _quote, _requestID, _success, _message];

_receipts set [_transactionKey, _receipt];

// =============================================================
// EXECUTE WEAPON BOX SERVICE
// =============================================================

if (_success && {_service isEqualTo "WEAPON_BOX"}) then {

    [_serviceObject, _transactionKey] spawn BLWK_fnc_spinRandomWeaponBox;
};

// =============================================================
// SYNCHRONISE PLAYER BALANCE
// =============================================================

if (_uid in _accounts) then {

    private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

    [_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];
};

// =============================================================
// RETURN RECEIPT
// =============================================================

_receipt remoteExecCall ["ASX_fnc_receiveServicePurchase", _sender];

// =============================================================
// LOG TRANSACTION
// =============================================================

[format ["Service purchase | Player: %1 | Service: %2 | Price: %3 | Success: %4 | Result: %5.", name _unit, _service, _quote, _success, _message], "INFO", "ECONOMY"] call ASX_fnc_log;

_success