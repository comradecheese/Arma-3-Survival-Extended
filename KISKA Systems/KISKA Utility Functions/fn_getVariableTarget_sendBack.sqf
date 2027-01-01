/* ----------------------------------------------------------------------------
Function: KISKA_fnc_getVariableTarget_sendBack

Description:
    The send back component of KISKA_fnc_getVariableTarget that is executed on the target.
    Shouldn't be called on its own.

Parameters:
    0: _namespace : <NAMESPACE, OBJECT, STRING, GROUP, CONTROL, or LOCATION> - The namespace to get the variable from
    1: _variableName : <STRING> - The string name of the varaible to get
    2: _saveVariable : <STRING> - A unique string name for the variable to be saved in on the sender's machine
    3: _defaultValue : <ANY> - If the variable does not exist for the target, what should be returned instead
    4: _sendBackTarget : <ANY> - The clientOwner id of whoever sent the request

Returns:
    NOTHING

Examples:
    (begin example)
        [
            _namespace,
            _variableName,
            _saveVariable,
            _defaultValue,
            clientOwner
        ] remoteExecCall ["KISKA_fnc_getVariableTarget_sendBack",_target];
    (end)

Author(s):
    Ansible2
    Modified by: comradecheese
---------------------------------------------------------------------------- */
scriptName "KISKA_fnc_getVariableTarget_sendBack";

// =============================================================
// VALIDATION
// =============================================================

if (!isServer) exitWith {nil};

if (!isRemoteExecuted) exitWith {nil};

if (isRemoteExecutedJIP || {canSuspend}) exitWith {nil};

if !(_this isEqualType []) exitWith {nil};

if (count _this != 5) exitWith {nil};

params [
    "_namespace",
    "_variableName",
    "_saveVariable",
    "_defaultValue",
    "_sendBackTarget"
];

if !(_variableName isEqualType "") exitWith {nil};

if !(_saveVariable isEqualType "") exitWith {nil};

if !(_sendBackTarget isEqualType 0) exitWith {nil};

private _sender = remoteExecutedOwner;

if (_sender <= 0) exitWith {nil};

if (_sendBackTarget != _sender) exitWith {nil};

// =============================================================
// ALLOWED VARIABLES
// =============================================================

if !(_variableName in [
    "KISKA_musicSystemIsRunning",
    "KISKA_randomMusic_timeBetween"
]) exitWith {nil};

// =============================================================
// VALIDATE RESPONSE VARIABLE
// =============================================================

private _prefix = format ["KISKA_GVT%1_", _sender];

if ((_saveVariable find _prefix) != 0) exitWith {nil};

private _suffix = _saveVariable select [count _prefix];

if (_suffix isEqualTo "" || {count _suffix > 12}) exitWith {nil};

if (((toArray _suffix) findIf {
    _x < 48 || {_x > 57}
}) >= 0) exitWith {nil};

// =============================================================
// RETRIEVE APPROVED VARIABLE
// =============================================================

private _value = switch (_variableName) do {

    case "KISKA_musicSystemIsRunning": {
        localNamespace getVariable [
            "KISKA_musicSystemIsRunning",
            false
        ]
    };

    case "KISKA_randomMusic_timeBetween": {
        localNamespace getVariable [
            "KISKA_randomMusic_timeBetween",
            [120, 180, 240]
        ]
    };
};

// =============================================================
// SEND RESPONSE
// =============================================================

if (_sender isEqualTo clientOwner) then {

    missionNamespace setVariable [_saveVariable, _value];

} else {

    missionNamespace setVariable [_saveVariable, _value, _sender];

};

nil
