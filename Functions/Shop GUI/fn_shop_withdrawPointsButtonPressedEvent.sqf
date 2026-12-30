#include "..\..\Headers\descriptionEXT\GUI\shopGUICommonDefines.hpp"
/* ----------------------------------------------------------------------------
Function: BLWK_fnc_shop_withdrawPointsButtonPressedEvent

Description:
	Activates when the withdraw points button is pressed.

	Takes out the number of points currently selected on the withdraw slider.

Parameters:
	0: _control : <CONTROL> - The control used to activate the function

Returns:
	NOTHING

Examples:
    (begin example)

		[myControl] call BLWK_fnc_shop_withdrawPointsButtonPressedEvent;

    (end)

Author(s):
	Ansible2 // Cipher
	Modified by: comradecheese
---------------------------------------------------------------------------- */
disableSerialization;

params ["_control"];

private _display = ctrlParent _control;
private _sliderControl = _display displayCtrl BLWK_SHOP_POINTS_WITHDRAW_SLIDER_IDC;

private _withdrawAmount = sliderPosition _sliderControl;
_withdrawAmount = floor _withdrawAmount;

if (_withdrawAmount <= 0) exitWith {};

["WITHDRAW", _withdrawAmount] call ASX_fnc_submitCommunityTransfer;