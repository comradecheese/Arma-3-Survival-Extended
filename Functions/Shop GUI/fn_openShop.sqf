#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_openShop

Description:
	Opens up shop GUI.

Parameters:
	NONE

Returns:
	NOTHING

Examples:
    (begin example)

		call BLWK_fnc_openShop;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
disableSerialization;

scriptName "BLWK_fnc_openShop";

// =============================================================
// VALIDATION
// =============================================================

if (!hasInterface) exitWith {};

if !(localNamespace getVariable ["ASX_accountReady", false]) exitWith {

    ["Economy account is still synchronising."] call KISKA_fnc_notification;
};

// =============================================================
// OPEN SHOP
// =============================================================

createDialog SHOP_DIALOG_STRING;