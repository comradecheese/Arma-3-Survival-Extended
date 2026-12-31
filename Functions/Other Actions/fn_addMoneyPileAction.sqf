/* ----------------------------------------------------------------------------
Function: BLWK_fnc_addMoneyPileAction

Description:
	Adds the action to get the points from a money pile.

	Executed from "BLWK_fnc_spawnLoot"

Parameters:
	0: _moneyPile : <OBJECT> - The pile of money to add the action to

Returns:
	NOTHING

Examples:
    (begin example)

		[moneyPile] call BLWK_fnc_addMoneyPileAction;

    (end)

Author(s):
	Hilltop(Willtop) & omNomios,
	Modified by: Ansible2 // Cipher // comradecheese
---------------------------------------------------------------------------- */
if (!hasInterface) exitWith {};

params ["_moneyPile"];

if (isNull _moneyPile) exitWith {};

// CIPHER COMMENT: may be a dirty edit, but don't really want anything else on this...
removeAllActions _moneyPile;

_moneyPile addAction [ 
	"<t color='#00ff00'>-- Collect Points --</t>",  
	{
		params ["_target", "_caller"];

		[_caller, _target, "MONEY_PILE"] remoteExecCall ["ASX_fnc_requestLootReward", 2]
	}, 
	nil, 
	1,  
	true,  
	false,  
	"", 
	"", 
	2.5 
];