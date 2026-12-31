/* ----------------------------------------------------------------------------
Function: ASX_fnc_requestCommunityTransfer

Description:
    Validates and processes community point transfers on the server.

Parameters:
    0: _unit      : OBJECT - Requesting player
    1: _direction : STRING - DEPOSIT or WITHDRAW
    2: _amount    : NUMBER - Points to transfer
    3: _requestID : STRING - Unique request identifier

Returns:
    BOOL
---------------------------------------------------------------------------- */

scriptName "ASX_fnc_requestCommunityTransfer";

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
    ["_direction", "", [""]],
    ["_amount", 0, [123]],
    ["_requestID", "", [""]]
];

if (isNull _unit || {!isPlayer _unit}) exitWith {false};

if !(_unit isKindOf "CAManBase") exitWith {false};

if !(_direction in ["DEPOSIT", "WITHDRAW"]) exitWith {false};

if !([_amount, false, true] call ASX_fnc_isValidPointAmount) exitWith {false};

if (_requestID isEqualTo "" || {count _requestID > 128}) exitWith {false};

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {false};

if ((owner _unit) != _sender) exitWith {false};

private _uid = getPlayerUID _unit;

if (_uid isEqualTo "") exitWith {false};

// =============================================================
// TRANSACTION RECORDS
// =============================================================

private _receipts = localNamespace getVariable "ASX_communityTransferReceipts";

private _transactionKey = format ["%1:%2", _uid, _requestID];

private _receipt = _receipts getOrDefault [_transactionKey, []];

// =============================================================
// VALIDATE TRANSACTION REPLAY
// =============================================================

if (!(_receipt isEqualTo []) && {!((_receipt select [0, 3]) isEqualTo [_requestID, _direction, _amount])}) exitWith {

    [format ["Community transfer rejected: transaction payload mismatch. Player: %1 | Request: %2.", name _unit, _requestID], "WARN", "ECONOMY"] call ASX_fnc_log;

    false
};

private _accounts = localNamespace getVariable "ASX_playerAccounts";

// =============================================================
// PROCESS NEW TRANSACTION
// =============================================================

if (_receipt isEqualTo []) then {

    private _success = false;
    private _message = "";

    if (_uid in _accounts) then {

        private _account = _accounts get _uid;

        private _personalPoints = _account get "balance";

        private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

        private _legacyCommunityPoints = missionNamespace getVariable ["BLWK_communityKillPoints", 0];

        switch (_direction) do {

            // =============================================================
            // DEPOSIT
            // =============================================================

            case "DEPOSIT": {

                if (_personalPoints >= _amount) then {

                    _account set ["balance", _personalPoints - _amount];

                    _communityPoints = _communityPoints + _amount;

                    _legacyCommunityPoints = _legacyCommunityPoints + _amount;

                    _success = true;

                    _message = format ["Deposited %1 points into the community pool.", _amount];

                } else {

                    _message = "Insufficient ASX personal points for deposit.";
                };
            };

            // =============================================================
            // WITHDRAW
            // =============================================================

            case "WITHDRAW": {

                if (_communityPoints >= _amount && {_legacyCommunityPoints >= _amount}) then {

                    _account set ["balance", _personalPoints + _amount];

                    _communityPoints = _communityPoints - _amount;

                    _legacyCommunityPoints = _legacyCommunityPoints - _amount;

                    _success = true;

                    _message = format ["Withdrew %1 points from the community pool.", _amount];

                } else {

                    _message = "Insufficient community points for withdrawal.";
                };
            };
        };

        // =============================================================
        // COMMIT COMMUNITY BALANCES
        // =============================================================

        if (_success) then {

            localNamespace setVariable ["ASX_communityPoints", _communityPoints];

            missionNamespace setVariable ["BLWK_communityKillPoints", _legacyCommunityPoints, true];

            [_communityPoints] remoteExecCall ["ASX_fnc_receiveCommunityBalance", BLWK_allClientsTargetID];

            [format ["Community transfer: %1 | Player: %2 | Amount: %3 | Personal: %4 | Community: %5.", _direction, name _unit, _amount, _account get "balance", _communityPoints], "INFO", "ECONOMY"] call ASX_fnc_log;

        } else {

            [format ["Community transfer rejected for %1: %2", name _unit, _message], "WARN", "ECONOMY"] call ASX_fnc_log;
        };

    } else {

        _message = "Player economy account not found.";
    };

    // Cache the result before sending confirmation
    _receipt = [_requestID, _direction, _amount, _success, _message];

    _receipts set [_transactionKey, _receipt];

    private _personalDelta = 0;

    if (_success) then {

        _personalDelta = if (_direction isEqualTo "DEPOSIT") then {
            -_amount
        } else {
            _amount
        };
    };

    private _status = if (_success) then {
        "COMMITTED"
    } else {
        "REJECTED"
    };

    [
        _uid,
        format ["COMMUNITY_%1", _direction],
        _requestID,
        _status,
        _personalDelta,
        -_personalDelta,
        _message
    ] call (localNamespace getVariable "ASX_appendTransaction");

} else {

    [format ["Returning existing community transfer receipt: %1.", _requestID], "DEBUG", "ECONOMY"] call ASX_fnc_log;
};

// =============================================================
// SYNCHRONISE PERSONAL BALANCE
// =============================================================

if (_uid in _accounts) then {

    private _account = _accounts get _uid;

    private _communityPoints = localNamespace getVariable ["ASX_communityPoints", 0];

    [_account get "balance", _communityPoints] remoteExecCall ["ASX_fnc_receiveBalances", _sender];
};

// =============================================================
// RETURN TRANSACTION RECEIPT
// =============================================================

_receipt remoteExecCall ["ASX_fnc_receiveCommunityTransfer", _sender];

_receipt select 3