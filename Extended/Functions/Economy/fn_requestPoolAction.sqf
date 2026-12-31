/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestPoolAction

Description:
    Processes community item pool transactions on the server.

Parameters:
    0: _unit      : OBJECT - Requesting player
    1: _action    : STRING - BUY or SELL
    2: _itemType  : STRING - BUILD or SUPPORT
    3: _target    : STRING - Catalogue class or pool entry ID
    4: _quote     : NUMBER - Expected transaction price
    5: _requestID : STRING - Transaction identifier

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestPoolAction";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (!isRemoteExecuted) exitWith {false};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {false};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {false};

params [
    ["_unit", objNull, [objNull]],
    ["_action", "", [""]],
    ["_itemType", "", [""]],
    ["_target", "", [""]],
    ["_quote", -1, [123]],
    ["_requestID", "", [""]]
];

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

if !(_action in ["BUY", "SELL", "WITHDRAW"]) exitWith {false};

if !(_itemType in ["BUILD", "SUPPORT"]) exitWith {false};

if !([_quote] call ASX_fnc_isValidPointAmount) exitWith {false};

if (_target isEqualTo "" || {count _target > 128}) exitWith {false};

if (_requestID isEqualTo "" || {count _requestID > 128}) exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0 || {(owner _unit) != _sender}) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

// =============================================================
// RETRIEVE ECONOMY DATA
// =============================================================

private _entries = localNamespace getVariable "ASX_poolEntries";

private _accounts = localNamespace getVariable "ASX_playerAccounts";

private _receipts = localNamespace getVariable "ASX_poolActionReceipts";

private _transactionKey = format ["%1:%2", _uid, _requestID];

private _orphaned = localNamespace getVariable "ASX_orphanedPoolReservations";

if (_transactionKey in _orphaned) exitWith {

    [format ["Pool delivery replay rejected: orphaned reservation %1.", _transactionKey], "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

private _receipt = _receipts getOrDefault [_transactionKey, []];

// =============================================================
// VALIDATE TRANSACTION REPLAY
// =============================================================

if (!(_receipt isEqualTo []) && {!((_receipt select [0, 5]) isEqualTo [_action, _itemType, _target, _quote, _requestID])}) exitWith {

    [format ["Pool transaction rejected: transaction payload mismatch. Player: %1 | Request: %2.", name _unit, _requestID], "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

private _reservations = localNamespace getVariable "ASX_poolReservations";

// =============================================================
// PROCESS NEW TRANSACTION
// =============================================================

if (_receipt isEqualTo []) then {

    private _success = false;
    private _message = "Community pool transaction rejected.";
    private _deliveryClass = "";

    if (_uid in _accounts) then {

        private _account = _accounts get _uid;

        private _balance = _account get "balance";

        switch (_action) do {

            // =============================================================
            // PURCHASE ITEM FOR POOL
            // =============================================================

            case "BUY": {

                private _catalogueEntry = [_itemType, _target] call ASX_fnc_getPoolCatalogueEntry;

                if (_catalogueEntry isEqualTo []) exitWith {
                    _message = "Invalid catalogue item.";
                };

                if (_itemType isEqualTo "SUPPORT" && {!(missionNamespace getVariable ["BLWK_supportDishFound", false])}) exitWith {
                    _message = "Support purchases have not been unlocked.";
                };

                _catalogueEntry params ["_className", "_displayName", "_price"];

                if !([_price] call ASX_fnc_isValidPointAmount) exitWith {
                    _message = "Invalid server-side item price.";
                };

                if (_price != _quote) exitWith {
                    _message = "Catalogue price mismatch.";
                };

                if (_balance < _price) exitWith {
                    _message = "Insufficient ASX personal points.";
                };

                private _nextID = (localNamespace getVariable ["ASX_nextPoolID", 0]) + 1;

                localNamespace setVariable ["ASX_nextPoolID", _nextID];

                private _entryID = format ["P%1", _nextID];

                private _entry = [
                    _entryID,
                    _itemType,
                    _className,
                    _displayName,
                    _price
                ];

                _account set ["balance", _balance - _price];

                _account set ["totalSpent", (_account get "totalSpent") + _price];

                _entries set [_entryID, _entry];

                _success = true;

                _message = format ["Purchased %1 for the community pool (%2 points).", _displayName, _price];
            };

            // =============================================================
            // SELL ITEM FROM POOL
            // =============================================================

            case "SELL": {

                private _entry = _entries getOrDefault [_target, []];

                if (_entry isEqualTo []) exitWith {
                    _message = "This item is no longer available.";
                };

                _entry params ["_entryID", "_storedType", "_className", "_displayName", "_price"];

                if (_storedType != _itemType) exitWith {
                    _message = "Community item type mismatch.";
                };

                if (_price != _quote) exitWith {
                    _message = "Community item price mismatch.";
                };

                // Remove the entry before awarding points
                _entries deleteAt _entryID;

                _account set ["balance", _balance + _price];

                _account set ["totalEarned", (_account get "totalEarned") + _price];

                _success = true;

                _message = format ["Sold %1 from the community pool (%2 points).", _displayName, _price];
            };

            // =============================================================
            // WITHDRAW ITEM FROM POOL
            // =============================================================

            case "WITHDRAW": {

                private _entry = _entries getOrDefault [_target, []];

                if (_entry isEqualTo []) exitWith {
                    _message = "This item is no longer available.";
                };

                _entry params [
                    "_entryID",
                    "_storedType",
                    "_className",
                    "_displayName",
                    "_price"
                ];

                if (_storedType != _itemType) exitWith {
                    _message = "Community item type mismatch.";
                };

                if (_price != _quote) exitWith {
                    _message = "Community item price mismatch.";
                };

                // Reserve item and remove it from the available pool
                _entries deleteAt _entryID;

                _reservations set [_transactionKey, _entry];

                _deliveryClass = _className;

                _success = true;

                _message = format ["Reserved %1 for withdrawal.", _displayName];
            };
            
        };
    } else {

        _message = "Player economy account not found.";
    };

    // =============================================================
    // RECORD TRANSACTION RECEIPT
    // =============================================================

    _receipt = [
        _action,
        _itemType,
        _target,
        _quote,
        _requestID,
        _success,
        _message,
        _deliveryClass
    ];

    _receipts set [_transactionKey, _receipt];

    private _personalDelta = 0;

    private _status = "REJECTED";

    if (_success) then {

        _status = "COMMITTED";

        switch (_action) do {

            case "BUY": {
                _personalDelta = -_quote;
            };

            case "SELL": {
                _personalDelta = _quote;
            };

            case "WITHDRAW": {
                _status = "RESERVED";
            };
        };
    };

    [
        _uid,
        format ["POOL_%1", _action],
        _requestID,
        _status,
        _personalDelta,
        0,
        _message
    ] call (localNamespace getVariable "ASX_appendTransaction");

    // =============================================================
    // SYNCHRONISE POOL
    // =============================================================

    if (_success) then {

        private _entryIDs = keys _entries;

        _entryIDs sort true;

        private _snapshot = _entryIDs apply {
            +(_entries get _x)
        };

        missionNamespace setVariable ["ASX_poolSnapshot", _snapshot, true];

        [_message, "INFO", "ECONOMY"] call ASX_fnc_log;

    } else {

        [_message, "WARN", "ECONOMY"] call ASX_fnc_log;
    };
};

// =============================================================
// SYNCHRONISE PLAYER BALANCE
// =============================================================

if (_uid in _accounts) then {

    private _account = _accounts get _uid;

    private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

    [_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];
};

// =============================================================
// SEND RECEIPT
// =============================================================

_receipt remoteExecCall ["ASX_fnc_receivePoolAction", _sender];

_receipt select 5