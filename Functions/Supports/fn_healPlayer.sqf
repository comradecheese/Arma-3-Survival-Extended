/* ----------------------------------------------------------------------------
Function: BLWK_fnc_healPlayer

Description:
	Heals the player when they select the action on The Crate

	Executed from the action added in "BLWK_fnc_prepareTheCratePlayer"

Parameters:
	0: _player : <OBJECT> - The person to heal

Returns:
	NOTHING

Examples:
    (begin example)

		[player] call BLWK_fnc_healPlayer;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_healPlayer";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {false};

params [
    ["_player", player, [objNull]]
];

if (isNull _player || {_player != player}) exitWith {false};

if (damage _player isEqualTo 0 && {!BLWK_ACELoaded}) exitWith {

    ["You have no damage to heal."] call KISKA_fnc_notification;

    false
};

// =============================================================
// SUBMIT SERVICE PURCHASE
// =============================================================

["HEAL"] call ASX_fnc_submitServicePurchase
