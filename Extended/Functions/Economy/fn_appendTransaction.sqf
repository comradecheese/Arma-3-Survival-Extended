/* ----------------------------------------------------------------------------
Function: ASX_appendTransaction

Description:
    Appends an entry to the server-side economy transaction journal.

Parameters:
    0: _uid            : STRING
    1: _category       : STRING
    2: _reference      : STRING
    3: _status         : STRING
    4: _personalDelta  : NUMBER
    5: _communityDelta : NUMBER
    6: _details        : STRING

Returns:
    NUMBER - Transaction ID, or -1 on failure
---------------------------------------------------------------------------- */

scriptName "ASX_appendTransaction";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {-1};

if !(localNamespace getVariable ["ASX_economyInitialized", false]) exitWith {-1};

if !(_this isEqualType []) exitWith {-1};

if (count _this != 7) exitWith {-1};

params [
    "_uid",
    "_category",
    "_reference",
    "_status",
    "_personalDelta",
    "_communityDelta",
    "_details"
];

if !(_uid isEqualType "") exitWith {-1};

if (_uid isEqualTo "") exitWith {-1};

if !(_category isEqualType "") exitWith {-1};

if !(_reference isEqualType "") exitWith {-1};

if !(_status isEqualType "") exitWith {-1};

if !(_details isEqualType "") exitWith {-1};

if !(_personalDelta isEqualType 0) exitWith {-1};

if !(_communityDelta isEqualType 0) exitWith {-1};

if (!finite _personalDelta || {!finite _communityDelta}) exitWith {-1};

// =============================================================
// RECORD TRANSACTION
// =============================================================

private _transactionID = -1;

isNil {

    _transactionID = (localNamespace getVariable ["ASX_nextTransactionID", 0]) + 1;

    localNamespace setVariable ["ASX_nextTransactionID", _transactionID];

    private _history = localNamespace getVariable "ASX_transactionHistory";

    private _entry = [
        _transactionID,
        serverTime,
        _uid,
        _category,
        _reference,
        _status,
        _personalDelta,
        _communityDelta,
        _details
    ];

    _history pushBack _entry;

    // =============================================================
    // ENFORCE HISTORY LIMIT
    // =============================================================

    private _limit = localNamespace getVariable ["ASX_transactionHistoryLimit", 4096];

    while {count _history > _limit} do {
        _history deleteAt 0;
    };
};

_transactionID