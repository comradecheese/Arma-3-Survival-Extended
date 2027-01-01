/* ----------------------------------------------------------------------------
Function: ASX_fnc_completePoolWithdrawal

Description:
    Finalizes a reserved community pool item withdrawal.

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_completePoolWithdrawal";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

if !(_this isEqualType []) exitWith {false};

if (count _this != 5) exitWith {false};

if !((_this select 3) isEqualType true) exitWith {false};

if !((_this select 4) isEqualType objNull) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_entryID", "", [""]],
    ["_requestID", "", [""]],
    ["_delivered", false, [true]],
    ["_object", objNull, [objNull]]
];

if (_entryID isEqualTo "" || {count _entryID > 128}) exitWith {false};

if (_requestID isEqualTo "" || {count _requestID > 128}) exitWith {false};

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

// =============================================================
// RETRIEVE DATA
// =============================================================

private _entries = localNamespace getVariable "ASX_poolEntries";

private _reservations = localNamespace getVariable "ASX_poolReservations";

private _results = localNamespace getVariable "ASX_poolWithdrawalResults";

private _transactionKey = format ["%1:%2", _uid, _requestID];

// =============================================================
// CHECK PREVIOUS COMPLETION
// =============================================================

private _previousResult = _results getOrDefault [_transactionKey, []];

if !(_previousResult isEqualTo []) exitWith {

    if !(_previousResult isEqualTo [_entryID, _requestID, _delivered]) exitWith {

        ["Pool withdrawal rejected: completion payload mismatch.", "WARN", "ECONOMY"] call ASX_fnc_log;

        false
    };

    _previousResult remoteExecCall ["ASX_fnc_receivePoolWithdrawalResult", _sender];

    true
};

// =============================================================
// VALIDATE RESERVATION
// =============================================================

private _entry = _reservations getOrDefault [_transactionKey, []];

if (_entry isEqualTo []) exitWith {false};

_entry params [
    "_reservedID",
    "_itemType",
    "_itemClass",
    "_displayName",
    "_price"
];

if (_reservedID != _entryID) exitWith {false};

if (!_delivered && {!isNull _object}) exitWith {false};

// =============================================================
// CHECK ORPHANED RESERVATION
// =============================================================

private _orphaned = localNamespace getVariable "ASX_orphanedPoolReservations";

if ((_transactionKey in _orphaned) && {!_delivered}) exitWith {

    [format ["Automatic restoration rejected for orphaned reservation %1.", _transactionKey], "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

// =============================================================
// VALIDATE DELIVERED CONSTRUCTION OBJECT
// =============================================================

private _isBuildDelivery = _delivered && {_itemType isEqualTo "BUILD"};

if (_isBuildDelivery) then {

    // Validation continues below before finalizing the reservation
};

if (_isBuildDelivery && {isNull _object || {(owner _object) != _sender}}) exitWith {false};

if (_isBuildDelivery && {(toLowerANSI (typeOf _object)) != (toLowerANSI _itemClass)}) exitWith {false};

if (_isBuildDelivery && {!((_object getVariable ["ASX_poolEntryID", ""]) isEqualTo "")}) exitWith {false};

if (_isBuildDelivery && {_object getVariable ["ASX_buildPurchaseProcessed", false]}) exitWith {

    ["Pool withdrawal rejected: construction object already registered.", "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

if (_itemType isEqualTo "SUPPORT" && {!isNull _object}) exitWith {false};

// =============================================================
// COMPLETE DELIVERY
// =============================================================

if (_delivered) then {

    if (_isBuildDelivery) then {

        // Register the deployed object as previously paid for
        _object setVariable ["ASX_buildPurchaseProcessed", true];

        private _registeredObjects = localNamespace getVariable ["ASX_transferableBuildObjects", []];

        _registeredObjects pushBackUnique _object;

        localNamespace setVariable ["ASX_transferableBuildObjects", _registeredObjects];

        _object setVariable ["ASX_buildPurchaseDebited", true];

        _object setVariable ["ASX_poolEntryID", _entryID];
    };

    [format ["Pool withdrawal completed: %1 (%2).", _entryID, _displayName], "INFO", "ECONOMY"] call ASX_fnc_log;

} else {

    // Restore failed withdrawal to the available pool
    _entries set [_entryID, _entry];

    private _entryIDs = keys _entries;

    _entryIDs sort true;

    private _snapshot = _entryIDs apply {
        +(_entries get _x)
    };

    missionNamespace setVariable ["ASX_poolSnapshot", _snapshot, true];

    [format ["Pool withdrawal failed. Restored %1 (%2).", _entryID, _displayName], "WARN", "ECONOMY"] call ASX_fnc_log;
};

// =============================================================
// CLEAR RESERVATION AND STORE RESULT
// =============================================================

_reservations deleteAt _transactionKey;

_orphaned deleteAt _transactionKey;

private _result = [
    _entryID,
    _requestID,
    _delivered
];

_results set [_transactionKey, _result];

[
    _uid,
    "POOL_DELIVERY",
    _requestID,
    if (_delivered) then {"DELIVERED"} else {"RESTORED"},
    0,
    0,
    _entryID
] call (localNamespace getVariable "ASX_appendTransaction");

// =============================================================
// SEND CONFIRMATION
// =============================================================

_result remoteExecCall ["ASX_fnc_receivePoolWithdrawalResult", _sender];

true