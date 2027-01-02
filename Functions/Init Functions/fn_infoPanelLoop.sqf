#include "..\..\Headers\descriptionEXT\GUI\infoPanelCommonDefines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_infoPanelLoop

Description:
	Runs a loop that constanly checks for changes to the info
	 displayed on the users upper left info panel.

	Executed from "initPlayerLocal.sqf"

Parameters:
	NONE

Returns:
	NOTHING

Examples:
    (begin example)
		[] spawn BLWK_fnc_infoPanelLoop;
    (end)

Author(s):
	Hilltop(Willtop) & omNomios,
	Modified by: Ansible2 // Cipher // comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_infoPanelLoop";

if (!hasInterface) exitWith {};

if (!canSuspend) exitWith {
	["Needs to executed in scheduled, now running in scheduled...",true] call KISKA_fnc_log;
	[] spawn BLWK_fnc_infoPanelLoop;
};

disableSerialization;

waitUntil {
	if ((!isNil "BLWK_numRespawnTickets") AND {!isNil "BLWK_currentWaveNumber"}) exitWith {true};
	sleep 1;
	false
};


(["infoPanelLayer"] call BIS_fnc_rsclayer) cutRsc [INFO_PANEL_DISPLAYNAME,"PLAIN",-1,false];
private _infoPanelDisplay = uiNamespace getVariable INFO_PANEL_DISPLAYNAME;

// =============================================================
// PLAYER POINTS
// =============================================================

private _playerPoints = -1;

private _pointsCtrl = _infoPanelDisplay displayCtrl INFO_PANEL_PLAYER_POINTS_IDC;

private _fn_updatePlayerPoints = {

    params ["_points"];

    if (_points < 0) then {
        _pointsCtrl ctrlSetText "Sync...";
    } else {
        _pointsCtrl ctrlSetText (str _points);
    };

    _pointsCtrl ctrlCommit 0;

    _playerPoints = _points;
};

// respawn tickets
private _numRespawnTickets = BLWK_numRespawnTickets;
private _ticketsCtrl = _infoPanelDisplay displayCtrl INFO_PANEL_RESPAWNS_NUM_IDC;
private _fn_updateRespawnTickets = {
	_ticketsCtrl ctrlSetText (str BLWK_numRespawnTickets);
	_ticketsCtrl ctrlCommit 0;
	_numRespawnTickets = BLWK_numRespawnTickets;
};

// current wave number
private _currentWave = BLWK_currentWaveNumber;
private _currentWaveCtrl = _infoPanelDisplay displayCtrl INFO_PANEL_WAVE_NUM_IDC;
private _fn_updateCurrentWave = {
	_currentWaveCtrl ctrlSetText (str BLWK_currentWaveNumber);
	_currentWaveCtrl ctrlCommit 0;
	_currentWave = BLWK_currentWaveNumber;
};

// in between waves notice
private _inBetweenWaves = BLWK_inBetweenWaves;
private _inbetweenWavesCtrl = _infoPanelDisplay displayCtrl INFO_PANEL_WAVE_STATUS_IDC;
private _fn_updateInBetweenWaves = {
	if (BLWK_inBetweenWaves) then {
		_inbetweenWavesCtrl ctrlSetText "IN BETWEEN";
		_inbetweenWavesCtrl ctrlSetTextColor [0,0.75,0.22,0.7];
	} else {
		_inbetweenWavesCtrl ctrlSetText "IN PROGRESS";
		_inbetweenWavesCtrl ctrlSetTextColor [1,0.1,0,0.57];
	};
	_inbetweenWavesCtrl ctrlCommit 0;
	_inBetweenWaves = BLWK_inBetweenWaves;
};

[(call ASX_fnc_getClientBalances) select 0] call _fn_updatePlayerPoints;
call _fn_updateRespawnTickets;
call _fn_updateCurrentWave;
call _fn_updateInBetweenWaves;

while {sleep 2; true} do {
	private _currentPlayerPoints = (call ASX_fnc_getClientBalances) select 0;

	if (_playerPoints isNotEqualTo _currentPlayerPoints) then {
		[_currentPlayerPoints] call _fn_updatePlayerPoints;
	};
	if (_numRespawnTickets isNotEqualTo BLWK_numRespawnTickets) then {
		call _fn_updateRespawnTickets
	};
	if (_currentWave isNotEqualTo BLWK_currentWaveNumber) then {
		call _fn_updateCurrentWave
	};
	if (_inBetweenWaves isNotEqualTo BLWK_inBetweenWaves) then {
		call _fn_updateInBetweenWaves
	};
};
