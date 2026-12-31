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

localNamespace setVariable ["ASX_processedSupportPurchases", createHashMap];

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

// =============================================================
// ITEM RECLAIMERS
// =============================================================

localNamespace setVariable ["ASX_itemReclaimers", createHashMap];

// =============================================================
// COMMUNITY ACCOUNT
// =============================================================

private _startingCommunityPoints = missionNamespace getVariable ["BLWK_startingCommunityKillPoints", 0];

localNamespace setVariable ["ASX_communityPoints", _startingCommunityPoints];

missionNamespace setVariable ["BLWK_communityKillPoints", _startingCommunityPoints, true];

// =============================================================
// SERVICE PURCHASE RECORDS
// =============================================================

localNamespace setVariable ["ASX_servicePurchaseReceipts", createHashMap];

localNamespace setVariable ["ASX_pendingBoxSpin", []];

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
// INITIALISATION COMPLETE
// =============================================================

localNamespace setVariable ["ASX_economyInitialized", true];

[format ["Economy manager initialised. Community balance: %1 points.", _startingCommunityPoints], "INFO", "ECONOMY"] call ASX_fnc_log;

true