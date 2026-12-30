#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_shop_depositPointsButtonPressedEvent

Description:
	Activates when the deposit points button is pressed.

	Takes out the number of points currently selected on the deposit slider.

Parameters:
	0: _control : <CONTROL> - The control used to activate the function

Returns:
	NOTHING

Examples:
    (begin example)

		[myControl] call BLWK_fnc_shop_depositPointsButtonPressedEvent;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
disableSerialization;

params ["_control"];

private _display = ctrlParent _control;

private _sliderControl = _display displayCtrl BLWK_SHOP_POINTS_DEPOSIT_SLIDER_IDC;

private _depositAmount = floor (sliderPosition _sliderControl);

if (_depositAmount <= 0) exitWith {};

["DEPOSIT", _depositAmount] call ASX_fnc_submitCommunityTransfer;