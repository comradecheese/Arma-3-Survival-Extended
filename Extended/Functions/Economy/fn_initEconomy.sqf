/* ----------------------------------------------------------------------------
Function: ASX_fnc_initEconomy

Description:
    Initialises the server-side economy manager.

Parameters:
    NONE

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_initEconomy";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {false};

if (isRemoteExecuted) exitWith {false};

if (localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {true};

["Initialising economy manager...", "INFO", "ECONOMY"] call ASX_fnc_log;

// =============================================================
// PERSONAL ACCOUNTS
// =============================================================

localNamespace setVariable ["ASX_playerAccounts", createHashMap];

// =============================================================
// SUPPORT PURCHASE RECORDS
// =============================================================

localNamespace setVariable ["ASX_supportPurchaseReceipts", createHashMap];

// =============================================================
// CONSTRUCTION PURCHASE RECORDS
// =============================================================

localNamespace setVariable ["ASX_buildPurchaseReceipts", createHashMap];

// =============================================================
// COMMUNITY TRANSFER RECORDS
// =============================================================

localNamespace setVariable ["ASX_communityTransferReceipts", createHashMap];

// =============================================================
// COMMUNITY ITEM POOL
// =============================================================

localNamespace setVariable ["ASX_poolEntries", createHashMap];

localNamespace setVariable ["ASX_nextPoolID", 0];

localNamespace setVariable ["ASX_poolActionReceipts", createHashMap];

missionNamespace setVariable ["ASX_poolSnapshot", [], true];

localNamespace setVariable ["ASX_poolReservations", createHashMap];

localNamespace setVariable ["ASX_poolWithdrawalResults", createHashMap];

localNamespace setVariable ["ASX_orphanedPoolReservations", createHashMap];

// =============================================================
// ITEM RECLAIMERS
// =============================================================

localNamespace setVariable ["ASX_itemReclaimers", createHashMap];

// =============================================================
// COMMUNITY ACCOUNT
// =============================================================

private _startingCommunityPoints = missionNamespace getVariable ["BLWK_startingCommunityKillPoints", 0];

localNamespace setVariable ["ASX_communityPoints", _startingCommunityPoints];

// =============================================================
// SERVICE PURCHASE RECORDS
// =============================================================

localNamespace setVariable ["ASX_servicePurchaseReceipts", createHashMap];

localNamespace setVariable ["ASX_pendingBoxSpin", []];

localNamespace setVariable ["ASX_pendingWeaponBoxDeliveries", createHashMap];

localNamespace setVariable [
    "ASX_completeWeaponBoxDelivery",
    compileFinal (preprocessFileLineNumbers "Extended\Functions\Economy\fn_completeWeaponBoxDelivery.sqf")
];

localNamespace setVariable ["ASX_activeBoxSpinKey", ""];

// =============================================================
// LOOT REWARDS
// =============================================================

localNamespace setVariable ["ASX_lootRewardObjects", createHashMap];

localNamespace setVariable ["ASX_nextLootRewardID", 0];

// =============================================================
// CIVILIAN PENALTY RECORDS
// =============================================================

localNamespace setVariable ["ASX_nextCivilianPenaltyID", 0];

// =============================================================
// TRANSACTION JOURNAL
// =============================================================

localNamespace setVariable ["ASX_transactionHistory", []];

localNamespace setVariable ["ASX_nextTransactionID", 0];

localNamespace setVariable ["ASX_transactionHistoryLimit", 4096];

localNamespace setVariable [
    "ASX_appendTransaction",
    compileFinal (preprocessFileLineNumbers "Extended\Functions\Economy\fn_appendTransaction.sqf")
];

// =============================================================
// PLAYER DISCONNECTION
// =============================================================

addMissionEventHandler ["PlayerDisconnected", {

    params ["_id", "_uid", "_name", "_jip", "_owner"];

    if (_uid isEqualTo "") exitWith {};

    private _reservations = localNamespace getVariable "ASX_poolReservations";

    private _orphaned = localNamespace getVariable "ASX_orphanedPoolReservations";

    private _prefix = format ["%1:", _uid];

    {
        private _transactionKey = _x;

        if ((_transactionKey find _prefix) isEqualTo 0) then {

            if !(_transactionKey in _orphaned) then {

                private _entry = _reservations get _transactionKey;

                private _requestID = _transactionKey select [count _prefix];

                _orphaned set [
                    _transactionKey,
                    [_uid, _entry select 0, serverTime]
                ];

                [
                    _uid,
                    "POOL_DELIVERY",
                    _requestID,
                    "UNCONFIRMED",
                    0,
                    0,
                    "Player disconnected during pool delivery."
                ] call (localNamespace getVariable "ASX_appendTransaction");

                [format ["Orphaned pool reservation: %1 | Player: %2.", _transactionKey, _name], "WARN", "ECONOMY"] call ASX_fnc_log;
            };
        };

    } forEach (keys _reservations);

    // =============================================================
    // UNCONFIRMED CONSTRUCTION PURCHASES
    // =============================================================

    private _buildReceipts = localNamespace getVariable "ASX_buildPurchaseReceipts";

    {
        private _transactionKey = _x;

        if ((_transactionKey find _prefix) isEqualTo 0) then {

            private _receipt = _buildReceipts get _transactionKey;

            if ((_receipt select 3) isEqualTo "APPROVED") then {

                _receipt set [3, "UNCONFIRMED"];

                _receipt set [
                    4,
                    "Player disconnected before construction delivery was confirmed."
                ];

                _buildReceipts set [_transactionKey, _receipt];

                [
                    _uid,
                    "BUILD_PURCHASE",
                    _receipt select 2,
                    "UNCONFIRMED",
                    0,
                    0,
                    _receipt select 0
                ] call (localNamespace getVariable "ASX_appendTransaction");

                [
                    format [
                        "Unconfirmed construction purchase: %1 | Player: %2.",
                        _transactionKey,
                        _name
                    ],
                    "WARN",
                    "ECONOMY"
                ] call ASX_fnc_log;
            };
        };

    } forEach (keys _buildReceipts);
    
}];

// =============================================================
// INITIALISATION COMPLETE
// =============================================================

localNamespace setVariable ["ASX_economyInitialized", true];

[format ["Economy manager initialised. Community balance: %1 points.", _startingCommunityPoints], "INFO", "ECONOMY"] call ASX_fnc_log;

true