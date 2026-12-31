/* ----------------------------------------------------------------------------
Function: BLWK_fnc_itemReclaimer_onSold

Description:
	Performs the sale of any objects in the reclaimer box when before it is sold
	 back.

	Executed from its onSold event added in the config "main build items.hpp"

Parameters:
	0: _reclaimerObject : <OBJECT> - The item reclaimer object

Returns:
	NOTHING

Examples:
    (begin example)
		[anObject] call BLWK_fnc_itemReclaimer_onSold;
    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "BLWK_fnc_itemReclaimer_onSold";

// Reclaimer sales must be processed through ASX.

false